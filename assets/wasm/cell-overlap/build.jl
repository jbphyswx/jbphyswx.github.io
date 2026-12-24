using WasmCodegen
include("model.jl")

# Run initial sweep natively so the module starts populated!
run_sweep()
set_scale(9.3)

c = WasmCodegen.with_trim_patches() do _, _
    WasmCodegen.compile([WasmCodegen.Entry(f, at) for (f, at) in ENTRIES])
end

out = joinpath(@__DIR__, "cell_overlap.wasm")
write(out, c.bytes)
println("Built cell_overlap.wasm: $(length(c.bytes)) bytes ($(round(length(c.bytes)/1024; digits=1)) KB), $(length(c.cgm.funcs)) functions")
println("Sample ell=9.3: area_c=$(get_last_area_c()), area_o=$(round(get_last_area_o(); digits=4)), exact_disk=$(round(pi*4.65^2; digits=4))")
println("Sample err_c=$(round(get_last_ec()/get_last_ed()-1; digits=5)), err_o=$(round(get_last_eo()/get_last_ed()-1; digits=5))")
