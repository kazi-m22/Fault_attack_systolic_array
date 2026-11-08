transcript off
onbreak {quit -force}
onerror {quit -force}
transcript on

asim +access +r +m+systolic_64x64_0  -L xil_defaultlib -L unisims_ver -L unimacro_ver -L secureip -O5 xil_defaultlib.systolic_64x64_0 xil_defaultlib.glbl

do {systolic_64x64_0.udo}

run 1000ns

endsim

quit -force
