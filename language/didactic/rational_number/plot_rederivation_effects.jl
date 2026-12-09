compute_base = false
model_file_name = "plot_stage1_v4.jl"
include(model_file_name)
curr_test_name = "good_curriculum"

symbolic_physical_task_names = ["is_a_number_task", "arithmetic_task", "subtraction_task", "compare_task", "compare_task_bad"]
total_tasks = sum(map(t -> test_name_to_task_dict[curr_test_name][t][2], symbolic_physical_task_names))

function plot_sym_phys_ratio(percentage, difficulty_coeff=0.0)
    println("plot_sym_phys_ratio")
    curr_plots = []
    full_knower_arrival_times_utility = []
    full_knower_arrival_times = []
    all_data = []

    @show percentage
    # include(model_file_name)
    num_physical_tasks = percentage * total_tasks 
    num_symbolic_tasks = total_tasks - num_physical_tasks 
    
    test_name_to_task_dict[curr_test_name]["is_a_number_task"] = (is_a_number_task, num_physical_tasks) 
    test_name_to_task_dict[curr_test_name]["arithmetic_task"] = (arithmetic_task, num_symbolic_tasks / 3) # + 1 
    test_name_to_task_dict[curr_test_name]["subtraction_task"] = (subtraction_task, num_symbolic_tasks / 3) # + 1
    test_name_to_task_dict[curr_test_name]["compare_task"] = (compare_task, num_symbolic_tasks / 9 * 2) # + 1
    test_name_to_task_dict[curr_test_name]["compare_task_bad"] = (compare_task_bad, num_symbolic_tasks / 9) # + 1

    line_plot, maxs, max_utility_plot, _, _, _, _, _, _, all_distributions_utility = run_test(curr_test_name, "", param_effects_memory_mod=0.0, param_effects_distance_mod=1.0, ret_all_dists=true, baseline_variant=true, infinite_scale=Dict(["default" => inf_cost, "param_effects_mod" => Dict("matter" => 0.0, "number" => 0.0)]), difficulty_coeff=difficulty_coeff)

    _, _, _, dist_plot, max_lots, max_lot_plot, accuracy_over_time_plot, average_accuracy_over_time_plot, all_distributions, _ = run_test(curr_test_name, "", param_effects_memory_mod=0.0, param_effects_distance_mod=1.0, ret_all_dists=true, infinite_scale=Dict(["default" => inf_cost, "param_effects_mod" => Dict("matter" => 0.0, "number" => 0.0)]), difficulty_coeff=difficulty_coeff)

    # line_plot, maxs, max_utility_plot, dist_plot, max_lots, max_lot_plot, accuracy_over_time_plot, average_accuracy_over_time_plot, all_distributions, all_distributions_utility = run_test(curr_test_name, "", param_effects_memory_mod=0.0, param_effects_distance_mod=1.0, forget=false, ret_all_dists=true)

    final_stage_arrival_times_utility = findall(x -> occursin("abstract infinite divisibility", x) && !occursin("arith", x), maxs) # max_lots
    if final_stage_arrival_times_utility == []
        arrival_time_utility = length(maxs) + 1
    else
        arrival_time_utility = minimum(final_stage_arrival_times_utility)
    end

    final_stage_arrival_times = findall(x -> occursin("abstract infinite divisibility", x) && !occursin("arith", x), max_lots) # max_lots
    if final_stage_arrival_times == []
        arrival_time = length(max_lots) + 1
    else
        arrival_time = minimum(final_stage_arrival_times)
    end

    arith_knower_arrival_time_utility = compute_arith_knower_arrival_time(maxs, "utility")
    arith_knower_arrival_time = compute_arith_knower_arrival_time(max_lots, "full")

    plot(dist_plot, max_lot_plot, layout=(2, 1), size=(1000, 1000))
    # p = plot(line_plot, max_utility_plot, dist_plot, max_lot_plot, average_accuracy_over_time_plot, layout=(5, 1), size=(1000, 2500))
    # save_fig_with_params(p, "$(test_name)_plot_curr_effects_$(percentage).png")

    plot(dist_plot, max_lot_plot, layout=(2, 1))

    push!(curr_plots, (deepcopy(line_plot), deepcopy(max_utility_plot)))
    push!(full_knower_arrival_times, arrival_time)
    push!(full_knower_arrival_times_utility, arrival_time_utility)
    push!(all_data, (line_plot, maxs, max_utility_plot, dist_plot, max_lots, max_lot_plot, accuracy_over_time_plot, average_accuracy_over_time_plot, all_distributions, all_distributions_utility))

    open("temp.txt", "w+") do f 
        write(f, join(full_knower_arrival_times, "\n"))
    end

    println("UTILITY MAXS")
    println(join(unique(maxs), "\n"))

    global test_name_to_task_dict = Dict(["good_curriculum" => deepcopy(good_task_dict), "bad_curriculum" => deepcopy(bad_task_dict)])
    return (curr_plots, arith_knower_arrival_time, arith_knower_arrival_time_utility, all_data)
end

function compute_arith_knower_arrival_time(maxs, mode="utility")
    if mode == "utility"
        fixed_names = map(x -> replace("_$(x[1:end-1])_language.jl", " " => "_"), maxs)
    else
        fixed_names = map(x -> replace("_$(x)", " " => "_"), maxs)
        fixed_names[1] = fixed_names[1][3:end]
    end
    indexed_names = map(n -> "$(findall(l -> occursin(n, l), language_names_pretty)[1])$(n)", fixed_names)

    arrival_time = length(maxs)
    for i in 1:length(indexed_names)
        name = indexed_names[i] 
        spec = language_name_to_spec[name]
        if spec["add_op"] == "RN" && spec["subtract_op"] == "RN" && spec["compare_op"] == "RN"
            arrival_time = i 
            break
        end
    end

    arrival_time
end

# curr_plots, arith_knower_arrival_time0, arith_knower_arrival_time_utility, all_data0 = plot_sym_phys_ratio(0.22)
# curr_plots, arith_knower_arrival_time1, arith_knower_arrival_time_utility, all_data1 = plot_sym_phys_ratio(0.25)
# curr_plots, arith_knower_arrival_time2, arith_knower_arrival_time_utility, all_data2 = plot_sym_phys_ratio(0.28)
# curr_plots, arith_knower_arrival_time3, arith_knower_arrival_time_utility, all_data3 = plot_sym_phys_ratio(0.31)
# curr_plots, arith_knower_arrival_time5, arith_knower_arrival_time_utility, all_data5 = plot_sym_phys_ratio(0.34)
# p = plot(all_data0[1][4], all_data0[1][6], all_data1[1][4], all_data1[1][6], all_data2[1][4], all_data2[1][6], all_data3[1][4], all_data3[1][6], all_data5[1][4], all_data5[1][6], layout=(10, 1), size=(1000, 3000), legend=false)

# xs = map(x -> x[1][1][end - 1][x[2]][5], [(all_data0, arith_knower_arrival_time0), 
#                               (all_data1, arith_knower_arrival_time1), 
#                               (all_data2, arith_knower_arrival_time2), 
#                               (all_data3, arith_knower_arrival_time3), 
#                               (all_data5, arith_knower_arrival_time5)])

physical_percentages = collect(0.0:0.01:1.0)

# argmaxs = []
# utility_arith_knower_arrivals = []
# for difficulty_coeff in [-0.5] # collect(0.0:0.1:1.0)
#     all_results = []
#     for percentage in physical_percentages
#         result = plot_sym_phys_ratio(percentage, difficulty_coeff)
#         s = 0.0
#         for x in [5, 6, 7, 9, 10, 11, 12, 13] 
#             s += result[end][1][end][end][x]  # s += result[end][1][end - 1][end][x] 
#         end
#         push!(all_results, s)
#         push!(utility_arith_knower_arrivals, result[3])
#     end
#     push!(argmaxs, argmax(all_results))
# end

all_results = []
for percentage in physical_percentages
    result = plot_sym_phys_ratio(percentage)
    push!(all_results, result)
end

# argmaxs = []
# all_results = []
# arith_knower_arrival_times = []
# arith_knower_arrival_times_utility = []
# for difficulty_coeff in [-0.5] # collect(0.0:0.1:1.0)
#     # all_results = []
#     for percentage in physical_percentages
#         result = plot_sym_phys_ratio(percentage, difficulty_coeff)
#         s = 0.0
#         for x in [5, 6, 7, 9, 10, 11, 12, 13] 
#             s += result[end][1][end - 1][end][x]  # s += result[end][1][end - 1][end][x] 
#         end
#         push!(all_results, s)
#         push!(arith_knower_arrival_times, result[2])
#         push!(arith_knower_arrival_times_utility, result[3])
#     end
#     push!(argmaxs, argmax(all_results))
# end

# COMMENTING ABOVE TEMPORARILY

function compute_arithmetic_accuracy(distribution; mode = "full", noise=0.0)
    # arithmetic_task_names = ["arithmetic_task", "subtraction_task", "compare_task", "compare_task_bad"]
    test_name_to_task_dict = Dict(["good_curriculum" => deepcopy(good_task_dict), "bad_curriculum" => deepcopy(bad_task_dict)])
    task_dict = test_name_to_task_dict[test_name]
    arithmetic_task_name_to_op_name = Dict(["arithmetic_task" => "add_op", "subtraction_task" => "subtract_op", "compare_task" => "compare_op", "compare_task_bad" => "compare_op"])

    total_tasks = sum(map(k -> task_dict[k][2], collect(keys(arithmetic_task_name_to_op_name))))

    accuracies = []
    for language_index in 1:length(distribution)
        language_name = language_names_pretty[language_index]
        language_spec = language_name_to_spec[language_name]

        has_analogy = language_spec["relate"] == "RN"

        accuracy = 0.0 
        for task_name in keys(arithmetic_task_name_to_op_name)
            task, task_weight = task_dict[task_name]
            op_name = arithmetic_task_name_to_op_name[task_name]

            base_acc = base_accuracies[language_name][task_name]

            if language_spec[op_name] == "RN" && (mode == "utility" || !has_analogy)
                final_acc = base_acc * 0.7
            else
                final_acc = base_acc
            end

            accuracy += final_acc * task_weight
        end

        accuracy = accuracy / total_tasks

        # if has_arithmetic 
        #     if has_analogy && mode != "utility"
        #         acc = 1.0
        #     else
        #         acc = 0.7
        #     end
        # else
        #     acc = 0.0
        # end

        accuracy = accuracy * (1 - noise)

        push!(accuracies, accuracy)
    end

    sum(accuracies .* distribution)
end

# # analogy-heavy curriculum


# # memorization-heavy curriculum
# # (curr_plots, 
# #  full_knower_arrival_times, 
# #  full_knower_arrival_times_utility, 
# #  all_data) = plot_sym_phys_ratio(0.1)

all_arith_knower_arrival_times = map(r -> r[2], all_results)
all_arith_knower_arrival_times_utility = map(r -> r[3], all_results)

combined_arith_knower_arrival_times = vcat(all_arith_knower_arrival_times..., all_arith_knower_arrival_times_utility...)
min_time = minimum(combined_arith_knower_arrival_times)
max_time = maximum(combined_arith_knower_arrival_times)

max_noise = 0.05
# mode = "utility" # "full"

# i = findall(x -> x == minimum(full_knower_arrival_times), full_knower_arrival_times)[1]
# println(physical_percentages[i])

# plot(map(x -> x[2], curr_plots)..., layout=(length(curr_plots), 1), title="", xlabel="", ylabel="", ticks=false, size=(4000, 4000))

# plot(curr_plots[1][1], curr_plots[1][2], layout=(2, 1))

# plot(map(x -> x[6], all_data)..., layout=(length(all_data), 1), title="", xlabel="", ylabel="", ticks=false, size=(4000, 4000))

colors = cgrad([:red, :gray, :green], [0.0, 0.5, 1.0])
function accuracy_change_heatmap(accuracies, model_name)
    n = length(accuracies)
    results = []
    for i in 1:n
        push!(results, []) 
        for j in 1:n 
            if j < i 
                push!(results[end], NaN)
            else
                push!(results[end], accuracies[j] - accuracies[i])
            end
        end
    end

    M = reduce(vcat, transpose.(results))

    @show maximum(filter(x -> !isnan(x), vcat(results...)))
    @show minimum(filter(x -> !isnan(x), vcat(results...)))

    h = heatmap(0.0:0.01:1.0, 0.0:0.01:1.0, aspect_ratio=:equal, M, 
            c = colors, 
            xlims=(0.0, 1.0), 
            ylims=(0.0,1.0), 
            clims=(-0.75, 0.75),
            titlefontsize=8,
            xguidefontsize=7,
            yguidefontsize=7,
            xtickfontsize=6,
            ytickfontsize=6,
            grid=false,
            title="$(model_name) Model: Arithmetic Improvement vs.\nControl & Intervention Curricula",
            ylabel="Control Physical Training",
            xlabel="Intervention Physical Training")

    h
end

# accuracy_change_heatmap(avg_accuracies)

line_plots = []
heatmaps = []
plot_data = []
for mode in ["utility", "full"]
    avg_accuracies = []
    for result in all_results 
        (curr_plots, 
        arith_knower_arrival_time, 
        arith_knower_arrival_time_utility, 
        all_data) = result 

        if mode == "full"
            shift = 1
            noise = (1 - (max_time - arith_knower_arrival_time) / (max_time - min_time)) * max_noise
        else
            shift = 0
            noise = (1 - (max_time - arith_knower_arrival_time_utility) / (max_time - min_time)) * max_noise
        end

        # noise = 0
        
        avg_acc = compute_arithmetic_accuracy(all_data[end][end - shift][end], mode = mode, noise = noise)
        push!(avg_accuracies, avg_acc)
    end

    model_name = mode == "utility" ? "U" : "UB"
    avg_accuracy_plot = plot(0.0:0.01:1.0, avg_accuracies, 
        ylims=(0.0, 1.0), 
        legend=false, 
        grid=false, 
        xlabel="Symbolic vs. Physical\nTraining Ratio", 
        ylabel="Accuracy", 
        title="$(model_name) Model: Average Arithmetic Performance\nvs. Training Ratio", 
        titlefontsize=8,
        xguidefontsize=7,
        yguidefontsize=7,
        xtickfontsize=6,
        ytickfontsize=6)
    push!(line_plots, avg_accuracy_plot)
    push!(heatmaps, accuracy_change_heatmap(avg_accuracies, model_name))
    push!(plot_data, avg_accuracies)
end

# plot(heatmaps..., layout=(1, 2))
# plot(line_plots..., heatmaps..., layout=(2, 2))
