# salvar plotly ou gr?
# plotly()
# gr()
using CSV, DataFrames, Plots, Statistics, Dates, StatsPlots

function ignore_overtime(str::AbstractString)
    if endswith(str, "ET") || endswith(str, "PEN.")
        result = split(str, " ")[1]
        score = split(result, ':')
        return "$(minimum(score)):$(minimum(score))"
    else
        return str
    end
end

df = CSV.read("data/all_sports.csv", DataFrame)[:,2:10]
filter!(x -> length(x[3]) > 1 && length(x[5]) > 1, df)
df[!,:Result] = ignore_overtime.(df.Result)
filter!(row -> all([48 <= Int64(chr) <= 58 for chr in row.Result]), df)
df[!,3:5] = parse.(Float64, df[:,3:5])
spl = split.(df.Result, ':')
df[!,:Home] = map(x -> parse(Int64, x[1]), spl)
df[!,:Away] = map(x -> parse(Int64, split(x[2], ' ')[1]), spl)
filter!(row -> !(row.Sport == "basketball" && row.Home == row.Away), df)
df = unique(df)
df[findall(x->endswith(x,'.'), df.Date),:Date] = [dt*"2023" for dt in df[findall(x->endswith(x,'.'), df.Date),:Date]]
df[!, :Date] = Date.(df.Date, "dd.mm.yyyy")
sort!(df, :Date)
df[!, :Sport] = replace(df.Sport, "basketball" => "Basquete", "handball" => "Handebol", "football" => "Futebol", "baseball" => "Beisebol", "hockey" => "Hóquei", "tennis" => "Tênis", "volleyball" => "Vôlei")


dict_sports_colors = Dict([sport => i for (i,sport) in enumerate(sort(unique(df.Sport)))])
has_draw = ["Handebol", "Futebol", "Hóquei"]
lucros(df::DataFrame, strat::Function) = [sum([row.Home>row.Away,row.Home==row.Away,row.Home<row.Away] .* Array(row[3:5]) .* strat(row)) - sum(strat(row)) for row in eachrow(df)]
strat_fav(row::DataFrameRow) = [Symbol(name) == findmin(row[3:5])[2] for name in names(row)[3:5]]
strat_zeb(row::DataFrameRow) = row[3] < row[5] ? [0,0,1] : [1,0,0]
strat_emp(row::DataFrameRow) = [0,1,0]

df[!,:Favorito] = [minimum(x[3:5]) for x in eachrow(df)]
df[!,:Zebra] = [maximum(x[[3,5]]) for x in eachrow(df)]
df[!,:Roubo] = [1/x[3] + 1/x[4] + 1/x[5] for x in eachrow(df)]
df[!,:Lucro_fav] = lucros(df, strat_fav)
df[!,:Lucro_zeb] = lucros(df, strat_zeb)
df[!,:Lucro_emp] = lucros(df, strat_emp)

sports = groupby(df, :Sport)
leagues = groupby(df, [:League, :Sport])


# favoritos pré-game
sort(combine(leagues, :Favorito => mean), 2)
sort(combine(sports, :Favorito => mean), 2)

# maior roubo
sort(combine(leagues, :Roubo => mean), 3)
sort(combine(sports, :Roubo => mean), 2)


casa = filter(row -> row.Home > row.Away, df)
findmax(casa[:,3])
filter(x -> x[3] > 20, casa)

away = filter(row -> row.Home < row.Away, df)
findmax(away[:,5])
filter(x -> x[5] > 20, away)


plot(title = "Lucro da estratégia de apostar no favorito", legend = :bottomleft); [plot!(gp.Date, cumsum(gp.Lucro_fav)/size(gp,1)*100, label = gp[1,:Sport], color = dict_sports_colors[gp[1,:Sport]]) for gp in sports]; plot!()
savefig("img/strats/favoritos")
plot(title = "Lucro da estratégia de apostar na zebra", legend = :bottomleft); [plot!(gp.Date, cumsum(gp.Lucro_zeb)/size(gp,1)*100, label = gp[1,:Sport], color = dict_sports_colors[gp[1,:Sport]]) for gp in sports]; plot!()
savefig("img/strats/zebras")
plot(title = "Lucro da estratégia de apostar no empate", legend = :bottomleft); [plot!(gp.Date, cumsum(gp.Lucro_emp)/size(gp,1)*100, label = gp[1,:Sport], color = dict_sports_colors[gp[1,:Sport]]) for gp in sports]; plot!()
savefig("img/strats/empates")

plot(title = "Lucro da estratégia de apostar no favorito", legend = :bottomleft); [plot!(gp.Date, cumsum(gp.Lucro_fav)/size(gp,1)*100, label = gp[1,:Sport], color = dict_sports_colors[gp[1,:Sport]]) for gp in sports]; pfav = plot!(ylim=(-10,1))
plot(title = "Lucro da estratégia de apostar na zebra", legend = :bottomleft); [plot!(gp.Date, cumsum(gp.Lucro_zeb)/size(gp,1)*100, label = gp[1,:Sport], color = dict_sports_colors[gp[1,:Sport]]) for gp in sports]; pzeb = plot!(ylim=(-10,1))
plot(title = "Lucro da estratégia de apostar no empate", legend = :bottomleft); [plot!(gp.Date, cumsum(gp.Lucro_emp)/size(gp,1)*100, label = gp[1,:Sport], color = dict_sports_colors[gp[1,:Sport]]) for gp in sports if gp[1,:Sport] in has_draw]; pemp = plot!(ylim=(-10,1))
plot(pfav, pemp, pzeb, layout = (3,1), link = :x, size = (750,750))
savefig("img/strats/layout")

plot(legend = :bottomleft); [plot!(gp.Date, cumsum(gp.Lucro_fav)/size(gp,1)*100, label = gp[1,:Sport]) for gp in sports]; plot!()
plot!(legend = :bottomleft); [plot!(gp.Date, cumsum(gp.Lucro_zeb)/size(gp,1)*100, line = :dash, color = i, label = nothing) for (i,gp) in enumerate(sports)]; plot!()
savefig("img/strats/conjunto")

leagues_lucros = combine(leagues, :Lucro_fav => mean, :Lucro_emp => mean, :Lucro_zeb => mean, :Lucro_fav => length)
idx_positivo = findall(i -> leagues_lucros[i,:Lucro_fav_mean]>0 || leagues_lucros[i,:Lucro_zeb_mean]>0, 1:size(leagues_lucros,1))
scatter(leagues_lucros[idx_positivo,:Lucro_fav_mean]*100, leagues_lucros[idx_positivo,:Lucro_zeb_mean]*100, label = false, series_annotations = text.(leagues_lucros[idx_positivo,:League], 8, :bottom)) # só positivos
scatter!(leagues_lucros.Lucro_fav_mean*100, leagues_lucros.Lucro_zeb_mean*100, label = false,
        color = [dict_sports_colors[s] for s in leagues_lucros.Sport], xlabel = "Lucro de apostar no favorito", ylabel = "Lucro de apostar na zebra",
        markersize = log.(leagues_lucros.Lucro_fav_length)) # todos
vline!([0], color = :black, line = :dash, label = false)
hline!([0], color = :black, line = :dash, label = false)
[scatter!(zeros(0), label = sp[1,:Sport], color = dict_sports_colors[sp[1,:Sport]]) for sp in sports]
plot!(title = "Lucro total de estratégias naïve por liga", legend = :topright)
savefig("img/strats/scatter leagues")




# grafico probabilidade pré/pos odd
plot(collect(.05:.05:.95), collect(.05:.05:.95), label = "Teórico", xlabel = "Probabilidade implícita da odd", ylabel = "Percentual de vitórias", color = :black, line = :dash)
for gp in sports
    green = vcat(gp.Home .> gp.Away, gp.Away .> gp.Home)

    closest_idxs = [findmin(abs.(1/odd .- collect(.05:.05:.95)))[2] for odd in vcat(gp[:,3],gp[:,5])]
    green_per_odd = [green[findall(x->x==i, closest_idxs)] for i in 1:length(collect(.05:.05:.95))]
    avg = [length(el) > 10 ? mean(el) : missing for el in green_per_odd]
    plot!(collect(.05:.05:.95), avg, color = dict_sports_colors[gp[1,:Sport]], label = gp[1,:Sport])
    scatter!(collect(.05:.05:.95), avg, color = dict_sports_colors[gp[1,:Sport]], label = nothing)
end
plot!()
savefig("img/postgame/comp per sport")

plot(collect(.05:.05:.95), collect(.05:.05:.95), label = "Teórico", xlabel = "Probabilidade implícita da odd", ylabel = "Percentual de vitórias", color = :black, line = :dash)
green = vcat(df.Home .> df.Away, df.Away .> df.Home)
closest_idxs = [findmin(abs.(1/odd .- collect(.05:.05:.95)))[2] for odd in vcat(df[:,3],df[:,5])]
green_per_odd = [green[findall(x->x==i, closest_idxs)] for i in 1:length(collect(.05:.05:.95))]
scatter!(collect(.05:.05:.95), mean.(green_per_odd), markersize = length.(green_per_odd) ./ 1000, label = "Observado", title = "Curva de calibração das cotações")
savefig("img/postgame/comp geral")


# filtrar jogos equilibrados de cada esporte e fazer confusion matrix heatmap
using Lighthouse
equil = filter(row -> 2 >= minimum(row[3:5]) >= 1.8, df)
sports_eq = groupby(equil, :Sport)
heatmaps = []
for sp in sports_eq
    if sp[1,:Sport] in has_draw
        pred = [findmin(x[3:5])[2] for x in eachrow(Matrix(sp))]
        real = [(row.Home>row.Away ? 1 : row.Away>row.Home ? 3 : 2) for row in eachrow(sp)]
        classes = ["Favorito", "Empate", "Zebra"]
    else
        pred = [findmin(x[[3,5]])[2] for x in eachrow(Matrix(sp))]
        real = [(row.Home>row.Away ? 1 : 2) for row in eachrow(sp)]
        classes = ["Favorito", "Zebra"]
    end
    confusion = Lighthouse.confusion_matrix(length(classes), zip(pred, real))
    # push!(heatmaps, heatmap(confusion ./ sum(confusion,dims=2), xticks = (1:length(classes), classes), yticks = (1:length(classes), classes), yflip=true,
    #                 xlabel = "Real", ylabel = "Previsto", title = sp[1,:Sport], c=:blues, clim = (.4,.6)))
    push!(heatmaps, heatmap(confusion ./ sum(confusion,dims=2), yflip=true, title = sp[1,:Sport], c=:blues, legend = false,
                        xticks = (1:length(classes), classes), yticks = (1:length(classes), classes), xrotation = 45, xlabel = "Real", ylabel = "Previsto"))
end
push!(heatmaps, heatmap(zeros(3,3) ./ zeros(3,3), xticks = (1:3, ["Favorito", "Empate", "Zebra"]), yticks = (1:3, ["Favorito", "Empate", "Zebra"]), yflip=true,
                xlabel = "Real", ylabel = "Previsto", c=:blues, clim = (.4,.6), xrotation = 45))
push!(heatmaps, heatmap(zeros(2,2) ./ zeros(2,2), xticks = (1:2, ["Favorito", "Zebra"]), yticks = (1:2, ["Favorito", "Zebra"]), yflip=true,
                xlabel = "Real", ylabel = "Previsto", c=:blues, clim = (.4,.6), xrotation = 45))

plot(heatmaps..., layout = (3,3), plot_title = "Matriz de confusão por esporte", size = (1000,800))
savefig("img/postgame/confusion_matrix")

[[findmin(x[3:5])[2] for x in eachrow(Matrix(sports_eq[1]))] .== [(row.Home>row.Away ? 1 : row.Away>row.Home ? 3 : 2) for row in eachrow(sports_eq[1])]]


# pré odds
violin(vcat([repeat([gp[1,:Sport]],size(gp,1)) for (i,gp) in enumerate(sports)]...),
        vcat([gp.Favorito for gp in sports]...), legend=false, ylabel = "Odd média do favorito")
violin(vcat([repeat([gp[1,:Sport]],size(gp,1)) for (i,gp) in enumerate(sports)]...),
        1 ./ vcat([gp.Favorito for gp in sports]...), legend=false, ylabel = "Probabilidade média do favorito")
savefig("img/pregame/violin")

# violin(vcat([repeat([gp[1,:League]],size(gp,1)) for (i,gp) in enumerate(leagues)]...),
#         vcat([gp.Favorito for gp in leagues]...), legend=false, ylabel = "Odd do favorito", permute = (:x,:y),
#         color = vcat([repeat([dict_sports_colors[gp[1,:Sport]]],size(gp,1)) for gp in leagues]...))


# stacked histogram
# fazer só os favoritos ou todas?
# groupedhist(vcat(1 ./ df[:,3], 1 ./ df[:,5]), group = vcat(df.Sport,df.Sport), bar_position = :stack, xlim = (0,1),
#             title = "Histograma de probabilidades de vitória por esporte", xlabel = "Probabilidade de vitória", ylabel = "Frequência")
# savefig("img/pregame/histograma")
# groupedhist(vcat(df.Favorito), group = df.Sport, bar_position = :stack, xlim = (1,3))
df[!, :Prob_fav] = 1 ./ df.Favorito
@df df density(:Prob_fav, group = :Sport, title = "Probabilidade de vitória do favorito por esporte", xlabel = "Probabilidade de vitória", ylabel = "Frequência")
savefig("img/pregame/histograma")


# barras verticais ordenadas com a média do odd-favorito de cada liga colorido por esporte
leagues_favs = sort(combine(leagues, :Favorito => mean), 3)
bar(1 ./ leagues_favs.Favorito_mean, ylabel = "Probabilidade média do favorito", xticks = (1:37, leagues_favs.League),
    permute = (:x,:y), ylim = (0,1), color = [dict_sports_colors[s] for s in leagues_favs.Sport], label = nothing)
[bar!(zeros(0), label = sp[1,:Sport], color = dict_sports_colors[sp[1,:Sport]]) for sp in sports]
plot!(legend = true)
savefig("img/pregame/barras")

# scatter risco-retorno
scatter([(mean(sp.Favorito)-1)*10 for sp in sports], [count(x->x>0,sp.Lucro_fav) / size(sp,1) for sp in sports], marker = :rect, xlabel = "Lucro potencial ao apostar 10 reais", ylabel = "Probabilidade de ganhar a aposta", markersize = 10, color = [dict_sports_colors[sp[1,:Sport]] for sp in sports], label = "Favorito")
scatter!([(mean(sp.Zebra)-1)*10 for sp in sports], [count(x->x>0,sp.Lucro_zeb) / size(sp,1) for sp in sports], marker = :star, markersize = 10, color = [dict_sports_colors[sp[1,:Sport]] for sp in sports], label = "Zebra")
scatter!([(mean(sp.X)-1)*10 for sp in sports], [count(x->x>0,sp.Lucro_emp) / size(sp,1) for sp in sports], marker = :circle, markersize = 10, color = [dict_sports_colors[sp[1,:Sport]] for sp in sports], label = "Empate", xlim = (0,60))
[plot!([1], [0], label = sp[1,:Sport], color = dict_sports_colors[sp[1,:Sport]]) for sp in sports]
plot!(legend = true, title = "Risco e retorno por estratégia e esporte")
savefig("img/strats/scatter symbols")



# 
green_draw_red = 2*vcat(Int64.(df.Home .> df.Away) .+ (df.Home .== df.Away)/2, Int64.(df.Away .> df.Home) .+ (df.Home .== df.Away)/2) .+ 1
closest_idxs = [findmin(abs.(1/odd .- collect(.05:.05:.95)))[2] for odd in vcat(df[:,3],df[:,5])]
mtx = zeros(19,3); [mtx[i,j] = count(x -> x == j, green_draw_red[findall(y->y==i,closest_idxs)]) for i in 1:19, j in 1:3]
groupedbar(mtx, bar_position = :stack, xticks = (1:20, collect(.05:.05:.95)), xrotation = 45, xlabel = "Probabilidade de vitória antes do jogo",
            ylabel = "Frequência", title = "Proporção de vitórias por probabilidade", color = vcat([permutedims(cgrad(:darkrainbow)[5:-1:3]) for i in 1:19]...),
            group = repeat(["Derrota", "Empate", "Vitória"], inner = 19))
savefig("img/postgame/stacked bars")


# teoria: tô considerando Overtime erroneamente no Hockey
"AWA." -> anula
"CAN." -> anula
"ET" -> empate
"PEN." -> empate
"RET." -> anula
"WO." -> anula
