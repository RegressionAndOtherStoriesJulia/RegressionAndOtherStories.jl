#!/bin/zsh
# runall.sh <project dir> <outdir>: every ROS notebook, one after another
D=${0:A:h}; P=$1; O=${2:A}; mkdir -p $O; cd $P
export JULIA_NUM_GC_THREADS=1   # 17.02 can crash with parallel garbage collection
for nb in notebooks/ROS/*.jl; do
  b=${nb:t:r}; k=${b%%-*}; [[ $b == Appendix* ]] && k=A
  [[ -f $O/${k}_nb.txt ]] && continue
  julia --project=. $D/collect.jl "$nb" "$O/$k" > "$O/${k}.log" 2>&1
  echo "$k exit=$? load=$(sysctl -n vm.loadavg)" >> $O/progress.txt
done
echo DONE >> $O/progress.txt
