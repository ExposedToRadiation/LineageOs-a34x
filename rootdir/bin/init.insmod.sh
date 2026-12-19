#!/vendor/bin/sh

########################################################
### init.insmod.cfg format:                          ###
### -----------------------------------------------  ###
### [insmod|setprop|enable/moprobe] [path|prop name] ###
### ...                                              ###
########################################################

if [ $# -eq 1 ]; then
  cfg_file=$1
else
  exit 1
fi

failed=0
loaded_lists=0
if [ -r "$cfg_file" ]; then
  while IFS="|" read -r action arg
  do
    case $action in
      "insmod") insmod $arg || failed=1 ;;
      "setprop")
        if [ "$arg" = vendor.all.modules.ready ]; then
          # A successful modprobe alone doesn't catch a truncated load list.
          for module in tzdev ccci_auxadc ccci_ccif ccci_dpmaif ccci_md_all ccci_util_lib ccci_cldma
          do
            if ! grep -q "^$module " /proc/modules; then
              echo "a34x: missing required module $module" >&2
              failed=1
            fi
          done
          [ "$loaded_lists" = 1 ] && [ "$failed" = 0 ] || exit 1
        fi
        times=1
        setprop $arg 1
        while [ "$?" -ne 0 ]
        do
          if [ $times -gt 128 ]; then
            exit 1
          fi
          let times++
          setprop $arg 1
        done ;;
      "enable") echo 1 > "$arg" || failed=1 ;;
      "modprobe")
        insmod_arg=${arg}
        for partition in system_dlkm vendor
        do
          found=0
          modules_dir_base="/${partition}/lib/modules"
          for modules_dir in ${modules_dir_base}/*/ ${modules_dir_base}
          do
            if [ ! -s "${modules_dir}/modules.load" ]; then
              continue
            fi
            found=1
            arg=$insmod_arg
            case ${insmod_arg} in
              "-b *" | "-b")
                arg="-b $(cat "$modules_dir/modules.load")" || exit 1 ;;
              "*" | "")
                arg="$(cat "$modules_dir/modules.load")" || exit 1 ;;
            esac
            if ! modprobe -a -d "$modules_dir" $arg; then
              echo "a34x: modprobe failed in $modules_dir" >&2
              failed=1
            fi
          done
          if [ "$found" = 0 ]; then
            echo "a34x: missing modules.load in $modules_dir_base" >&2
            failed=1
          fi
        done
        loaded_lists=1
    esac
  done < "$cfg_file"
  exit "$failed"
else
  exit 2
fi

