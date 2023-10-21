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
lucros(df::DataFrame, strat::Function) = [sum([row.Home>row.Away,row.Home==row.Away,row.Home<row.Away] .* Array(row[3:5]) .* strat(row)) - sum(strat(row)) for row in eachrow(df)]
strat_fav(row::DataFrameRow) = [Symbol(name) == findmin(row[3:5])[2] for name in names(row)[3:5]]
strat_zeb(row::DataFrameRow) = row[3] < row[5] ? [0,0,1] : [1,0,0]
strat_emp(row::DataFrameRow) = [0,1,0]

df[!,:Favorito] = [minimum(x[3:5]) for x in eachrow(df)]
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

plot(legend = :bottomleft); [plot!(gp.Date, cumsum(gp.Lucro_fav)/size(gp,1)*100, label = gp[1,:Sport]) for gp in sports]; plot!()
plot!(legend = :bottomleft); [plot!(gp.Date, cumsum(gp.Lucro_zeb)/size(gp,1)*100, line = :dash, color = i, label = nothing) for (i,gp) in enumerate(sports)]; plot!()
savefig("img/strats/conjunto")

leagues_lucros = combine(leagues, :Lucro_fav => mean, :Lucro_emp => mean, :Lucro_zeb => mean, :Lucro_fav => length)
scatter(leagues_lucros.Lucro_fav_mean*100, leagues_lucros.Lucro_zeb_mean*100, legend = false, series_annotations = text.(leagues_lucros.League, 8, :bottom),
        color = [dict_sports_colors[s] for s in leagues_lucros.Sport], xlabel = "Lucro de apostar no favorito", ylabel = "Lucro de apostar na zebra",
        markersize = log.(leagues_lucros.Lucro_fav_length))
vline!([0], color = :black, line = :dash)
hline!([0], color = :black, line = :dash)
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
scatter!(collect(.05:.05:.95), mean.(green_per_odd), markersize = length.(green_per_odd) ./ 1000, label = "Observado")

savefig("img/postgame/comp geral")


# pré odds
violin(vcat([repeat([gp[1,:Sport]],size(gp,1)) for (i,gp) in enumerate(sports)]...),
        vcat([gp.Favorito for gp in sports]...), legend=false, ylabel = "Odd média do favorito")
savefig("img/pregame/violin")

# violin(vcat([repeat([gp[1,:League]],size(gp,1)) for (i,gp) in enumerate(leagues)]...),
#         vcat([gp.Favorito for gp in leagues]...), legend=false, ylabel = "Odd do favorito", permute = (:x,:y),
#         color = vcat([repeat([dict_sports_colors[gp[1,:Sport]]],size(gp,1)) for gp in leagues]...))


# stacked histogram
# fazer só os favoritos ou todas?
groupedhist(vcat(df[:,3],df[:,5]), group = vcat(df.Sport,df.Sport), bar_position = :stack, xlim = (1,6),
            title = "Histograma de odds por esporte", xlabel = "Odd", ylabel = "Frequência")
savefig("img/pregame/histograma")
# groupedhist(vcat(df.Favorito), group = df.Sport, bar_position = :stack, xlim = (1,3))


# barras verticais ordenadas com a média do odd-favorito de cada liga colorido por esporte
leagues_favs = sort(combine(leagues, :Favorito => mean), 3)
bar(leagues_favs.Favorito_mean, ylabel = "Odd média do favorito", xticks = (1:37, leagues_favs.League),
    permute = (:x,:y), ylim = (0,2.5), color = [dict_sports_colors[s] for s in leagues_favs.Sport], legend = false)
savefig("img/pregame/barras")







# teoria: tô considerando Overtime erroneamente no Hockey
"AWA." -> anula
"CAN." -> anula
"ET" -> empate
"PEN." -> empate
"RET." -> anula
"WO." -> anula
