#!/bin/bash

GPU=0
NT=5
PSET=0

source /usr/local/gromacs-2022.6/bin/GMXRC

init=step5_input
rest_prefix=step5_input
mini_prefix=step6.0_minimization
equi_prefix=step6.%d_equilibration
#set prod_prefix = step7_production
#set prod_step   = step7

# Minimization

gmx grompp -f ${mini_prefix}.mdp -o ${mini_prefix}.tpr -c ${init}.gro -r ${rest_prefix}.gro -p topol.top -n index.ndx -maxwarn 1
gmx mdrun -v -deffnm ${mini_prefix} -gpu_id $GPU -nt $NT -pin on -pinoffset $PSET -pinstride 1  >& ${mini_prefix}.job


# Equilibration
cnt=3
cntmax=7

for (( cnt=1; cnt <= cntmax; cnt+=1 ))
#while ((${cnt} <= ${cntmax}))
do
    pcnt=$((cnt-1))
    istep=`printf ${equi_prefix} ${cnt}`
    pstep=`printf ${equi_prefix} ${pcnt}`
	echo $istep
	echo $pstep

    if ((${cnt} == 1)); then
	pstep=${mini_prefix}
    echo $pstep	
	fi
    if [[ ! -f  ${istep}.gro ]]; then
    gmx grompp -f ${istep}.mdp -o ${istep}.tpr -c ${pstep}.gro -r ${rest_prefix}.gro -p topol.top -n index.ndx
    gmx mdrun -v -deffnm ${istep} -gpu_id $GPU -nt $NT -pin on -pinoffset $PSET -pinstride 1 -nb gpu -bonded gpu -pme gpu -pmefft gpu -update gpu -cpi -cpo -cpt 15
    #cnt=$(( cnt+1 ))
	fi
done

cd ../
cd mdrun100
gmx grompp -f v.mdp -o md.tpr -c pr6.gro -p topol.top -n index.ndx
gmx mdrun -v -deffnm md -gpu_id $GPU -nt $NT -pin on -pinoffset $PSET -pinstride 1 -nb gpu -bonded gpu -pme gpu -pmefft gpu -update gpu -cpi -cpo -cpt 15 >& md.job