# create a git worktree of the current repo next to its main checkout
#
# feat/new-feature -> ~/new-feature-nixcfg
# feat/new-feature -> ~/personal/new-feature-nixcfg
# feat/new-feature --dir ~/dev -> ~/dev/new-feature-nixcfg
#
# if the repo is nixcfg, flakeDir in the new worktree is rewritten to point to it

# .git dir shared by all worktrees of the repo that contains `dir`
#   ~/nixcfg/lib -> ~/nixcfg/.git
def git-common-dir [dir: path]: nothing -> string {
  let common = git -C $dir rev-parse --path-format=absolute --git-common-dir | complete
  if $common.exit_code != 0 {
    error make {msg: $"($dir) is not inside a git repository"}
  }
  $common.stdout | str trim
}

# git has no repo name, so take it from the remote url, falling back to the main checkout dir
# without the <branch>- prefix this script adds
#   git@github.com:daniqss/skongctl       -> skongctl
#   https://github.com/daniqss/nixcfg.git -> nixcfg
#   no remote, ~/dev/foo                   -> foo
#   no remote, ~/dev/main-foo on main      -> foo
def repo-name [main_dir: path]: nothing -> string {
  let remotes = git -C $main_dir remote | lines
  let remote = if "origin" in $remotes {
    "origin"
  } else {
    $remotes | get 0?
  }
  if $remote == null {
    let dir_name = $main_dir | path basename
    # empty on a detached HEAD
    let branch = git -C $main_dir branch --show-current | str trim | split row "/" | last
    let prefix = $"($branch)-"
    if ($branch | is-not-empty) and ($dir_name | str starts-with $prefix) and ($dir_name != $prefix) {
      return ($dir_name | str substring ($prefix | str length)..)
    }
    return $dir_name
  }
  git -C $main_dir remote get-url $remote
  | str trim
  | str replace --regex '/+$' ''
  | split row --regex '[/:]'
  | last
  | str replace --regex '\.git$' ''
}

# checks out `branch` in `target`, creating it from `base` if it doesn't exist
def add-worktree [
  main_dir: path
  target: path
  branch: string
  base: string
] {
  let has_ref = {|ref| (git -C $main_dir show-ref --verify --quiet $ref | complete).exit_code == 0 }
  if (do $has_ref $"refs/heads/($branch)") or (do $has_ref $"refs/remotes/origin/($branch)") {
    # existing local branch, or remote one (git creates the tracking branch)
    git -C $main_dir worktree add $target $branch
  } else {
    git -C $main_dir worktree add -b $branch $target $base
  }
}

# points flakeDir to the worktree without git seeing the change
def hide-flake-dir [git_dir: path, target: path] {
  # files with a flakeDir path, e.g.
  #   nixos default:  "/home/${username}/nixcfg"
  #   home-manager:   "/home/${username}/personal/nixcfg/"
  let files = (
    git -C $target ls-files "*.nix" | lines
    | where {|file| open --raw ($target | path join $file) | find --regex '[Ff]lakeDir.*"[^"]*/nixcfg/?";' | is-not-empty }
  )
  if ($files | is-empty) { return }

  # git filter that only touches the flakeDir line, the rest of the file behaves as usual:
  #   smudge (checkout):          .../nixcfg             -> .../<worktree path>
  #   clean (status, diff, add):  .../<worktree path>    -> .../nixcfg
  # <worktree path> is the worktree relative to the dir holding the main checkout:
  #   ~/new-feature-nixcfg     -> new-feature-nixcfg
  #   ~/dev/new-feature-nixcfg -> dev/new-feature-nixcfg
  # so git never sees the change and it can't be committed, but nix reads the file from disk
  # in the main checkout the path is nixcfg, so both are no-ops there
  # the config is shared by every worktree, so the path is worked out each time the filter runs
  let rel = r#'m=$(git rev-parse --path-format=absolute --git-common-dir); m=${m%/*}; r=${PWD#${m%/*}/}'#
  git -C $target config filter.flakedir.smudge ($rel + r#'; sed -E "/[Ff]lakeDir/ s#/nixcfg(/?\";)#/$r\1#"'#)
  git -C $target config filter.flakedir.clean ($rel + r#'; sed -E "/[Ff]lakeDir/ s#/$r(/?\";)#/nixcfg\1#"'#)

  # attributes in .git/info so they aren't committed either
  let attributes = $git_dir | path join info attributes
  mkdir ($attributes | path dirname)
  let existing = if ($attributes | path exists) {
    open --raw $attributes | lines
  } else {
    []
  }
  $files
  | each {|file| $"($file) filter=flakedir" }
  | where {|line| $line not-in $existing }
  | each {|line| $"($line)\n" | save --append --raw $attributes }
  | ignore

  # checkout again so the smudge filter rewrites them
  $files | each {|file| rm ($target | path join $file) } | ignore
  git -C $target checkout -- ...$files

  print $"flakeDir points to ($target | path basename) in: ($files | str join ', ')"
  print "  (hidden from git with the flakedir filter in .git/config and .git/info/attributes)"
}

def main [
  branch: string
  --repo(-r): path # repo to take the worktree from, defaults to the current dir
  --base(-b): string = "HEAD" # where a new branch starts from
  --dir(-d): path # dir to create the worktree in, defaults to the one holding the main checkout
] {
  let parent_dir = $dir
  let dir = $repo | default $env.PWD | path expand

  # main checkout, even when called from inside another worktree
  let git_dir = git-common-dir $dir
  let main_dir = $git_dir | path dirname

  # resolve base where we are, since the worktree is added from the main checkout
  # HEAD in a worktree on docs/foo -> refs/heads/docs/foo
  # origin/main -> refs/remotes/origin/main (keeps upstream tracking)
  # HEAD~2, detached HEAD -> commit hash
  let symbolic = git -C $dir rev-parse --symbolic-full-name $base | str trim
  let base = if ($symbolic | str starts-with "refs/") {
    $symbolic
  } else {
    git -C $dir rev-parse --verify $"($base)^{commit}" | str trim
  }
  let repo_name = repo-name $main_dir

  # ~/nixcfg + feat/new-feature -> ~/new-feature-nixcfg
  # with --dir ~/dev             -> ~/dev/new-feature-nixcfg
  let name = $branch | split row "/" | last
  let parent = $parent_dir | default ($main_dir | path dirname) | path expand
  let target = $parent | path join $"($name)-($repo_name)"
  if ($target | path exists) {
    error make {msg: $"($target) already exists"}
  }

  add-worktree $main_dir $target $branch $base

  # worktree add doesn't fetch submodules, the new checkout has them as empty dirs
  if ($target | path join .gitmodules | path exists) {
    git -C $target submodule update --init --recursive
  }

  if $repo_name == "nixcfg" {
    hide-flake-dir $git_dir $target
  }

  print $"worktree ready at ($target)"
}
