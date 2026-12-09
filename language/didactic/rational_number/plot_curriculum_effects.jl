

compute_base = false
model_file_name = "plot_stage1_v4.jl" # model_file_name = "temp_plot_stage1_v4.jl"
include(model_file_name)
curr_test_name = "good_curriculum"

physical_percentages = collect(0.0:0.01:1.0)
# physical_percentages = [0.3]

symbolic_physical_task_names = ["is_a_number_task", "arithmetic_task", "subtraction_task", "compare_task", "compare_task_bad"]
total_tasks = sum(map(t -> test_name_to_task_dict[curr_test_name][t][2], symbolic_physical_task_names))

num_infinite_div_space_tasks = test_name_to_task_dict[curr_test_name]["get_to_zero_space_task"][2]
num_infinite_div_number_tasks = test_name_to_task_dict[curr_test_name]["get_to_zero_rationals_task"][2]
num_infinite_div_matter_tasks = test_name_to_task_dict[curr_test_name]["get_to_zero_weight_task"][2]

difficulty_coeff_to_all_data = Dict()
# difficulty_coeffs = [-0.5]
difficulty_coeffs = collect(-0.5:0.1:0.5)
# difficulty_coeffs = collect(0.1:0.1:0.5)
# difficulty_coeffs = collect(0.6:0.1:1.0)
# difficulty_coeffs = filter(x -> !(x in [0.0, 0.4]), collect(0.0:0.1:1.0))
# difficulty_coeffs = [0.1, 0.2, 0.3]
# difficulty_coeffs = [0.5, 0.6, 0.7]
# difficulty_coeffs = [0.8, 0.9, 1.0]
optimal_curricula = []
all_dist_argmaxs = []
arrival_times = []
for d in difficulty_coeffs 
    @show d
    global difficulty_coeff = d
    curr_plots = []
    full_knower_arrival_times_utility = []
    full_knower_arrival_times = []
    all_data = []
    all_dist_argmaxs_for_d = []

    for percentage in physical_percentages 
        @show percentage
        # include(model_file_name)
        num_physical_tasks = percentage * total_tasks 
        num_symbolic_tasks = total_tasks - num_physical_tasks 
        
        test_name_to_task_dict[curr_test_name]["is_a_number_task"] = (is_a_number_task, num_physical_tasks) 
        test_name_to_task_dict[curr_test_name]["arithmetic_task"] = (arithmetic_task, num_symbolic_tasks / 3) # + 1 
        test_name_to_task_dict[curr_test_name]["subtraction_task"] = (subtraction_task, num_symbolic_tasks / 3) # + 1
        test_name_to_task_dict[curr_test_name]["compare_task"] = (compare_task, num_symbolic_tasks / 9 * 2) # + 1
        test_name_to_task_dict[curr_test_name]["compare_task_bad"] = (compare_task_bad, num_symbolic_tasks / 9) # + 1

        # test_name_to_task_dict[curr_test_name]["get_to_zero_space_task"] = (get_to_zero_space_task, min(2 * percentage, 2.0) * num_infinite_div_space_tasks) 
        # test_name_to_task_dict[curr_test_name]["get_to_zero_rationals_task"] = (get_to_zero_rationals_task, min(2 * percentage, 2.0) * num_infinite_div_number_tasks)
        # test_name_to_task_dict[curr_test_name]["get_to_zero_weight_task"] = (get_to_zero_weight_task, min(2 * percentage, 2.0) * num_infinite_div_matter_tasks)

        # test_name_to_task_dict[curr_test_name]["get_to_zero_space_task"] = (get_to_zero_space_task, 0) 
        # test_name_to_task_dict[curr_test_name]["get_to_zero_rationals_task"] = (get_to_zero_rationals_task, 0)
        # test_name_to_task_dict[curr_test_name]["get_to_zero_weight_task"] = (get_to_zero_weight_task, 0)

        line_plot, maxs, max_utility_plot, _, _, _, _, _, _, all_distributions_utility = run_test(curr_test_name, "", param_effects_memory_mod=0.0, param_effects_distance_mod=1.0, infinite_scale=Dict(["default" => inf_cost, "param_effects_mod" => Dict("matter" => 0.0, "number" => 0.0)]), forget=false, baseline_variant=true, ret_all_dists=true, difficulty_coeff=d)

        final_stage_arrival_times_utility = findall(x -> occursin("rational arithmetic understanding", x) || occursin("infinite", x) && !occursin("arith", x), maxs) # max_lots
        if final_stage_arrival_times_utility == []
            arrival_time_utility = length(maxs) + 1
        else
            arrival_time_utility = minimum(final_stage_arrival_times_utility)
        end

        _, _, _, dist_plot, max_lots, max_lot_plot, accuracy_over_time_plot, average_accuracy_over_time_plot, all_distributions, _ = run_test(curr_test_name, "", param_effects_memory_mod=0.0, infinite_scale=Dict(["default" => inf_cost, "param_effects_mod" => Dict("matter" => 0.0, "number" => 0.0)]), param_effects_distance_mod=1.0, forget=false, baseline_variant=false, ret_all_dists=true, difficulty_coeff=d)

        final_stage_arrival_times = findall(x -> occursin("rational arithmetic understanding", x) || occursin("infinite", x) && !occursin("arith", x), max_lots) # max_lots
        if final_stage_arrival_times == []
            arrival_time = length(max_lots) + 1
        else
            arrival_time = minimum(final_stage_arrival_times)
        end

        # plot(dist_plot, max_lot_plot, layout=(2, 1), size=(1000, 1000))
        # p = plot(line_plot, max_utility_plot, dist_plot, max_lot_plot, average_accuracy_over_time_plot, layout=(5, 1), size=(1000, 2500))
        # save_fig_with_params(p, "$(test_name)_plot_curr_effects_$(percentage).png")

        # plot(dist_plot, max_lot_plot, layout=(2, 1))

        # push!(curr_plots, (deepcopy(line_plot), deepcopy(max_utility_plot)))
        push!(full_knower_arrival_times, arrival_time)
        push!(full_knower_arrival_times_utility, arrival_time_utility)
        # push!(all_data, (line_plot, maxs, max_utility_plot, dist_plot, max_lots, max_lot_plot, accuracy_over_time_plot, average_accuracy_over_time_plot))
        push!(all_data, (nothing, maxs, nothing, nothing, max_lots, max_lot_plot, nothing, nothing))

        s = 0.0
        s_utility = 0.0
        for x in [5, 6, 7, 9, 10, 11, 12, 13] 
            s += all_distributions[end][x]  # s += result[end][1][end - 1][end][x] 
            s_utility += all_distributions_utility[end][x]
        end
        push!(all_dist_argmaxs_for_d, (s, s_utility))

        push!(arrival_times, (arrival_time, arrival_time_utility))

        open("temp_right.txt", "w+") do f 
            write(f, join(full_knower_arrival_times, "\n"))
        end

        println("UTILITY MAXS")
        println(join(unique(maxs), "\n"))
    end
    push!(all_dist_argmaxs, (argmax(map(x -> x[1], all_dist_argmaxs_for_d)), argmax(map(x -> x[2], all_dist_argmaxs_for_d)), all_dist_argmaxs_for_d))

    i = findall(x -> x == minimum(full_knower_arrival_times), full_knower_arrival_times)[1]
    println(physical_percentages[i])

    push!(optimal_curricula, (physical_percentages[i], full_knower_arrival_times))

    # plot(map(x -> x[2], curr_plots)..., layout=(length(curr_plots), 1), title="", xlabel="", ylabel="", ticks=false, size=(4000, 4000))

    # plot(curr_plots[1][1], curr_plots[1][2], layout=(2, 1))

    # plot(map(x -> x[6], all_data)..., layout=(length(all_data), 1), title="", xlabel="", ylabel="", ticks=false, size=(4000, 4000))

    difficulty_coeff_to_all_data[d] = all_data
end

old_difficulty_coeff_to_all_data = deepcopy(difficulty_coeff_to_all_data)

labels = map(x -> """$(x)$(x != 0 ? "0" : "")th percentile""", collect(10:-1:0))
full_plots = []
for i in 1:length(difficulty_coeffs) 
    all_data = difficulty_coeff_to_all_data[difficulty_coeffs[i]]
    full_plot = plot(plot(map(x -> x[6], all_data)..., layout=(length(all_data), 1), title="", xlabel="", ylabel="", ticks=false, size=(4000, 4000)))
    push!(full_plots, full_plot)
end

p_ = plot(full_plots[1], full_plots[6], full_plots[end], layout=(1, 3), size=(12000, 12000))
savefig(p_, "curriculum_effects.png")
# for d in difficulty_coeffs 
#     data = difficulty_coeff_to_all_data[d]
#     data = map(x -> (nothing, x[2], nothing, nothing, x[5], nothing, nothing, nothing), data)
#     k = replace("$(d)", "." => "")
#     JLD.save("difficulty_coeff_to_all_data$(k).jld", "data$(k)", data)
# end

# # reconstruct difficulty_coeff_to_all_data
# for d in collect(0.0:0.1:1)
#     k = replace("$(d)", "." => "")
#     difficulty_coeff_to_all_data[d] = JLD.load("difficulty_coeff_to_all_data$(k).jld")["data$(k)"]
# end

# # plot arrival times 
# UB_data = []
# U_data = []

# for d in difficulty_coeffs[1:11] # filter(x -> !(x in [0.0, 0.4]), collect(0.0:0.1:1)) # difficulty_coeffs 
#     all_data = difficulty_coeff_to_all_data[d]

#     UB_full_knower_arrival_times = [] 
#     U_arith_and_analogy_arrival_times = []
#     for i in 1:length(all_data)
#         maxs = all_data[i][2]
#         max_lots = all_data[i][5]

#         final_stage_arrival_times = findall(x -> occursin("rational arithmetic understanding", x) || occursin("infinite", x) && !occursin("arith", x), max_lots) # max_lots
#         if final_stage_arrival_times == []
#             arrival_time = length(max_lots) + 1
#         else
#             arrival_time = minimum(final_stage_arrival_times)
#         end
#         push!(UB_full_knower_arrival_times, arrival_time)

#         U_arith_and_analogy_arrival_times_ = findall(x -> occursin("rational arithmetic understanding", x) || occursin("infinite", x) && !occursin("arith", x), maxs) # max_lots
#         if U_arith_and_analogy_arrival_times_ == []
#             arrival_time = length(max_lots) + 1
#         else
#             arrival_time = minimum(U_arith_and_analogy_arrival_times_)
#         end
#         push!(U_arith_and_analogy_arrival_times, arrival_time)
#     end
#     push!(UB_data, UB_full_knower_arrival_times)
#     push!(U_data, U_arith_and_analogy_arrival_times)
# end

# # plot(all_data[1][4], legend=false)

# # colors = reverse(collect(palette(:acton25)[1:1:(2 * length(difficulty_coeffs) - 1)]))
# colors = reverse(collect(palette(:acton25)[1:1:(1 * length(difficulty_coeffs) )]))
# labels = map(x -> """$(x)$(x != 0 ? "0" : "")th percentile""", collect(10:-1:0))

# p = nothing
# for i in 1:length(UB_data) 
#     UB_data_at_d = UB_data[i]
#     if i == 1 
#         p = plot(physical_percentages, UB_data_at_d, color=colors[i], label=labels[i], linewidth=2)
#     else
#         plot!(physical_percentages, UB_data_at_d, color=colors[i], label=labels[i], linewidth=2)
#     end
# end

# p2 = nothing
# for i in 1:length(U_data[1:end]) 
#     U_data_at_d = U_data[i]
#     if i == 1 
#         p2 = plot(physical_percentages, U_data_at_d, color=colors[i], label=labels[i], linewidth=2)
#     else
#         plot!(physical_percentages, U_data_at_d, color=colors[i], label=labels[i], linewidth=2)
#     end
# end

# p_summary = plot(p, p2, layout=(2, 1), size=(1000, 1000))

# initial_memory_index = 1
# final_memory_index = 9

# initial_memory_min_arrival_time = minimum(UB_data[initial_memory_index])
# initial_memory_min_arrival_ratio = findall(x -> x == initial_memory_min_arrival_time, UB_data[initial_memory_index])[1]

# final_memory_min_arrival_time = minimum(UB_data[final_memory_index])
# final_memory_min_arrival_ratio = findall(x -> x == final_memory_min_arrival_time, UB_data[final_memory_index])[1]

# midpoint_ratio = Int(round((initial_memory_min_arrival_ratio + final_memory_min_arrival_ratio) / 2))

# delta = min(abs(initial_memory_min_arrival_ratio - midpoint_ratio), final_memory_min_arrival_ratio - midpoint_ratio)

# init_test_ratio = midpoint_ratio - delta 
# final_test_ratio = midpoint_ratio + delta 

# init_test_index = init_test_ratio
# final_test_index = final_test_ratio
# midpoint_test_index = midpoint_ratio

# UB_change_data = []
# for i in collect(initial_memory_index:final_memory_index)
#     UB_data_at_d = UB_data[i]
#     init_test_arrival_time = UB_data_at_d[init_test_index]
#     final_test_arrival_time = UB_data_at_d[final_test_index]
#     midpoint_test_arrival_time = UB_data_at_d[midpoint_test_index]

#     init_change = init_test_arrival_time - midpoint_test_arrival_time
#     final_change = final_test_arrival_time - midpoint_test_arrival_time

#     push!(UB_change_data, [-init_change, -final_change])
# end

# U_change_data = []
# for i in collect(initial_memory_index:final_memory_index)
#     U_data_at_d = U_data[i]
#     init_test_arrival_time = U_data_at_d[init_test_index]
#     final_test_arrival_time = U_data_at_d[final_test_index]
#     midpoint_test_arrival_time = U_data_at_d[midpoint_test_index]

#     init_change = init_test_arrival_time - midpoint_test_arrival_time
#     final_change = final_test_arrival_time - midpoint_test_arrival_time

#     push!(U_change_data, [-init_change, -final_change])
# end

# memory_indexes = collect(initial_memory_index:final_memory_index)

# UB_init_direction_plot = bar(memory_indexes, reverse(map(p -> p[1], UB_change_data)), ylims=(-200.0, 200.0), legend=false, color="#666666ff")
# UB_final_direction_plot = bar(memory_indexes, reverse(map(p -> p[2], UB_change_data)), ylims=(-200.0, 200.0), legend=false, color="#ff0000ff")
# UB_change_plot = bar(memory_indexes, reverse(map(p -> p[2] - p[1], UB_change_data)), ylims=(-200.0, 200.0), legend=false, color="#d46262ff")

# U_init_direction_plot = bar(memory_indexes, reverse(map(p -> p[1], U_change_data)), ylims=(-15.0, 15.0), legend=false, color="#666666ff")
# U_final_direction_plot = bar(memory_indexes, reverse(map(p -> p[2], U_change_data)), ylims=(-15.0, 15.0), legend=false, color="#ff0000ff")
# U_change_plot = bar(memory_indexes, reverse(map(p -> p[2] - p[1], U_change_data)), ylims=(-15.0, 15.0), legend=false, color="#d46262ff")

# p_changes = plot(UB_final_direction_plot, UB_init_direction_plot, UB_change_plot, U_final_direction_plot, U_init_direction_plot, U_change_plot, layout=(2, 3), size=(1000, 1000))

# plot(p_summary, p_changes, layout=(1, 2), size=(2000, 1000), grid=false)

# grouped_bar_UB = groupedbar(memory_indexes[1:9], reverse(transpose(reduce(hcat, reverse(UB_change_data))), dims=2), bar_position = :dodge, ylims=(-150.0, 150.0), color=["#ff0000ff" "#666666ff" ], grid=false, legend=false)
# grouped_bar_U = groupedbar(memory_indexes[1:9], reverse(transpose(reduce(hcat, reverse(U_change_data))), dims=2), bar_position = :dodge, color=["#ff0000ff" "#666666ff"], ylims=(-10, 10), grid=false, legend=false)

# plot(grouped_bar_UB, grouped_bar_U, layout=(2, 1), size=(1000, 2000))

# p_summary