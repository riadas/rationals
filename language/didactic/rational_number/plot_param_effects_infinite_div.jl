model_file_name = "plot_stage1_v4.jl"
include(model_file_name)
curr_test_name = "good_curriculum"

function check_phase_order(phase_list, first_phase_prefixes, second_phase_prefixes, missing_index)
    phase_list_str = join(unique(phase_list))
    if occursin("matter", phase_list_str) || occursin("number", phase_list_str)
        0.0
    else
        1.0
    end
end

number_modifiers = collect(0.0:0.02:1.0)
# number_modifiers = [0.0]
matter_modifiers = collect(0.0:0.02:1.0)

arrs = []
results = []
for number_modifier_index in 1:length(number_modifiers)
    @show number_modifier_index 
    number_modifier = number_modifiers[number_modifier_index]
    @show number_modifier 
    
    utility_results = []
    MAP_results = []

    # modifiers = collect(-1.0:0.1:3.0) # collect(-0.59:0.01:0.59) # collect(-1.18:0.02:1.18)
    for modifier_index in 1:length(matter_modifiers)
        @show modifier_index 
        modifier = matter_modifiers[modifier_index]

        (line_plot, 
        maxs, 
        max_utility_plot, 
        dist_plot, 
        max_lots, 
        max_lot_plot, 
        accuracy_over_time_plot, 
        average_accuracy_over_time_plot) = run_test(curr_test_name, "", infinite_scale=Dict(["default" => 50.0, "param_effects_mod" => Dict("matter" => modifier, "number" => number_modifier)]))

        # utility order check
        utility_correct_order = check_phase_order(maxs, ["splitting", "ungrounded"], ["understanding", "infinite"], length(max_lots) + 1)
        MAP_correct_order = check_phase_order(max_lots, ["splitting", "ungrounded"], ["understanding", "infinite"], length(max_lots) + 1)

        push!(utility_results, utility_correct_order)
        push!(MAP_results, MAP_correct_order)
    end

    utility_valid_plot = bar(ones(length(matter_modifiers)), color = map(i -> [:red, :green][Int(i) + 1], utility_results), xrotation=305, size=(600, 100), legend=false, xlabel="LoT Stage", ylims=(0.0, 1.0), linecolor=:match, bar_width=1)
    MAP_valid_plot = bar(ones(length(matter_modifiers)), color = map(i -> [:red, :green][Int(i) + 1], MAP_results), xrotation=305, size=(600, 100), legend=false, xlabel="LoT Stage", ylims=(0.0, 1.0), linecolor=:match, bar_width=1)

    push!(arrs, (number_modifier, utility_results, MAP_results))
    push!(results, (number_modifier, utility_valid_plot, MAP_valid_plot))

    # plot(utility_valid_plot, MAP_valid_plot, layout=(2,1), size=(1000, 200))
    utility_plot = results[1][2]
    plots = [utility_plot, map(r -> r[end], results)...]

    # plot(plots..., layout=(length(plots), 1), size=(1000, 120 * length(plots)), xlabel="", bar_width=1)

    plot(map(p -> bar(p, bar_width=1, linecolor=:match), plots)..., layout=(length(plots), 1), size=(500, 50 * length(plots)), xlabel="", xticks=false, yticks=false)
end

map_plot = results[1][3]
plots = [map_plot, map(r -> r[end - 1], results)...]

plot(plots..., layout=(length(plots), 1), size=(1000, 120 * length(plots)), xlabel="", bar_width=1)

plot(map(p -> bar(p, bar_width=1, linecolor=:match), plots)..., layout=(length(plots), 1), size=(2500, 50 * length(plots)), xlabel="", xticks=false, yticks=false)