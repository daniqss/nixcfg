# pin every cpu to its base frequency without turbo, so benchmark runs are comparable.
# `auto` restores the boot defaults (powersave governor, turbo on, full range)

const pstate = "/sys/devices/system/cpu/intel_pstate"

def policies []: nothing -> list<string> {
  glob /sys/devices/system/cpu/cpufreq/policy* | sort
}

def read [path: string]: nothing -> string {
  open --raw $path | str trim
}

def write [path: string, value: any] {
  $value | into string | save --force $path
}

def need-root [cmd: string] {
  if not (is-admin) {
    error make --unspanned { msg: $"bench-cpu ($cmd) needs root: sudo bench-cpu ($cmd)" }
  }
}

# show the turbo state and each policy's governor and frequency range
def main [] {
  print $"no_turbo: (read $'($pstate)/no_turbo')"
  policies | each {|p|
    {
      policy: ($p | path basename)
      governor: (read $'($p)/scaling_governor')
      epp: (read $'($p)/energy_performance_preference')
      min_khz: (read $'($p)/scaling_min_freq' | into int)
      max_khz: (read $'($p)/scaling_max_freq' | into int)
      cur_khz: (read $'($p)/scaling_cur_freq' | into int)
    }
  }
}

# turn turbo off and lock every cpu at its base frequency
def "main fixed" [] {
  need-root fixed
  write $"($pstate)/no_turbo" 1
  for p in (policies) {
    let base = read $"($p)/base_frequency"
    write $"($p)/scaling_governor" performance
    write $"($p)/energy_performance_preference" performance
    # max first, so min is never set above it
    write $"($p)/scaling_max_freq" $base
    write $"($p)/scaling_min_freq" $base
  }
  main
}

# restore powersave, balance_performance, turbo and the full frequency range
def "main auto" [] {
  need-root auto
  write $"($pstate)/no_turbo" 0
  for p in (policies) {
    # the governor goes first, intel_pstate refuses other epp values under performance
    write $"($p)/scaling_governor" powersave
    write $"($p)/energy_performance_preference" balance_performance
    write $"($p)/scaling_min_freq" (read $"($p)/cpuinfo_min_freq")
    write $"($p)/scaling_max_freq" (read $"($p)/cpuinfo_max_freq")
  }
  main
}

# alias of the default command
def "main status" [] {
  main
}
