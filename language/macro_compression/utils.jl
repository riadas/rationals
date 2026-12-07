function size(x::Expr, infinite_scale=1.0)
    s = 1
    for arg in x.args 
        s += size(arg, infinite_scale)
    end
    s
end

function size(x::Symbol, infinite_scale=1.0)
    x == :infinite ? (infinite_scale isa Dict ? infinite_scale["default"] : infinite_scale) : 1
end

function size(x::Union{Int, String, Bool, Nothing}, infinite_scale=1.0)
    1
end

function size(x::QuoteNode, infinite_scale=1.0)
    size(x.value, infinite_scale)
end

function size(x::LineNumberNode, infinite_scale=1.0)
    0
end

function compute_size(lang_str; infinite_scale=1.0)
    expr_str = """quote 
        $(lang_str)    
    end
    """

    expr = eval(Meta.parse(expr_str))
    size(expr, infinite_scale)
end

function compute_size_of_file(file_path; infinite_scale=1.0)
    global text = ""
    open(file_path, "r") do f 
        global text = read(f, String)
    end

    compute_size(text, infinite_scale=infinite_scale)
end

function normalize(l)
    l = l .- minimum(l)
    l = l ./ maximum(l)
    l
end

function compute_memory_costs_compressed(; infinite_scale=1.0, helpers_derivable=false, normalized=true, param_effects_memory_mod=0.0, baseline_variant=false)
    helpers_derivable_folder = helpers_derivable ? "helpers_derivable" : "helpers_not_derivable"
    directory = "language/macro_compression/auto_generated_variant/$(helpers_derivable_folder)/4_secondary_compressed/"
    filenames = language_names_pretty 

    sizes = []
    for filename in filenames
        spec = language_name_to_spec[filename]
        file_path = "$(directory)/$(filename)"
        s = compute_size_of_file(file_path, infinite_scale=infinite_scale)
        
        if infinite_scale isa Dict 
            for domain in keys(infinite_scale["param_effects_mod"])
                if occursin(domain, filename) || occursin("abstract", filename)
                    s += infinite_scale["default"] * infinite_scale["param_effects_mod"][domain]
                end
            end
        end
        push!(sizes, s)
    end 

    relate_size = sizes[4]
    for i in 1:length(filenames)
        spec = language_name_to_spec[filenames[i]]
        s = sizes[i]
        if spec["relate"] == "RN"
            s = s - relate_size + relate_size * (1.0 + param_effects_memory_mod)
        end
        sizes[i] = s
    end

    if baseline_variant 
        # analogy does not compress size of arithmetic in baseline model (U) variant 
        # subtract smaller arithmetic size (5/4), add larger arithmetic size (8/3)
        shift = (sizes[8] - sizes[3]) - (sizes[5] - sizes[4])

        new_sizes = []
        for i in 1:length(filenames)
            filename = filenames[i] 
            language_spec = language_name_to_spec[filename]
            has_analogy = language_spec["relate"] == "RN"
            has_arithmetic = language_spec["add_op"] == "RN" && language_spec["subtract_op"] == "RN" && language_spec["compare_op"] == "RN"

            if has_analogy && has_arithmetic 
                new_size = sizes[i] + shift 
                push!(new_sizes, new_size)
            else
                push!(new_sizes, sizes[i])
            end
        end
        sizes = new_sizes
        
        old_size4 = sizes[4]
        sizes[4] = sizes[3] + sizes[8] - sizes[5]
        for i in 1:length(filenames)
            filename = filenames[i] 
            language_spec = language_name_to_spec[filename]
            has_analogy = language_spec["relate"] == "RN"

            if has_analogy && i != 4
                sizes[i] = sizes[i] - old_size4 + sizes[4]
            end
        end

    end

    if normalized 
        normalize(sizes)
    else
        sizes
    end
end