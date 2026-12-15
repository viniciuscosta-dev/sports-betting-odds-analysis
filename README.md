# Sports Betting Odds Analysis

Análise exploratória de odds de casas de apostas em **7 esportes** (futebol, basquete, beisebol, hóquei, tênis, vôlei e handebol), com coleta própria via web scraping e visualizações em **Python (pandas, matplotlib, seaborn)** e **Julia (Plots.jl)**.

Projeto acadêmico desenvolvido para a disciplina de **Visualização de Dados** da **PUC-Rio**, no período **2023.2**.

> **Aviso:** este é um trabalho acadêmico de análise de dados. Nada aqui é recomendação de aposta ou de investimento.

![Lucro de estratégias naive por esporte](img/strats/conjunto.png)

## Perguntas investigadas

### Esportes e ligas
- Quais têm mais favoritos (pré-jogo)?
- Quais têm mais zebras (pós-jogo, comparado às odds)?
- Quanto se ganharia ou perderia com estratégias naive (apostar sempre no favorito, sempre na zebra, sempre no empate)?
- Comparações entre competições masculinas e femininas e o fator casa.

### Casas de apostas (futebol europeu)
- Com qual casa e qual estratégia naive se ganharia ou perderia mais dinheiro?
- O quão parecidas são as odds das casas entre si (quais são mais correlacionadas)?
- Qual casa tem a maior margem (o "roubo", ou *juice*) embutida nas odds?

## Dados

| Arquivo | Origem | Conteúdo |
|---|---|---|
| `data/fut.csv`, `bask.csv`, `base.csv`, `hock.csv`, `ten.csv`, `vol.csv`, `hand.csv` | [BetExplorer](https://www.betexplorer.com/), coletado com `scraper.py` | Resultados e odds médias (1 / X / 2) por partida, temporadas 2011–2023 |
| `data/all_sports.csv` | Junção dos arquivos acima | Base única com os 7 esportes |
| `data/football_data.csv`, `data/betfront.csv` | [European football (Kaggle)](https://www.kaggle.com/datasets/sashchernuh/european-football), exportado com `sql reader.py` | Resultados e odds de várias casas de apostas (Bet365, Pinnacle, William Hill etc.) nas ligas europeias |

- As siglas das casas de apostas em `football_data.csv` estão explicadas em [`casas-aposta-legenda.txt`](casas-aposta-legenda.txt).
- Os dados foram coletados para fins exclusivamente acadêmicos. Os direitos sobre eles pertencem às respectivas fontes; consulte os termos de uso do BetExplorer e a licença do dataset no Kaggle antes de reutilizá-los.
- `data/football_data.csv` tem cerca de 48 MB.

## Estrutura

```
.
├── scraper.py                     # coleta das odds no BetExplorer (7 esportes)
├── sql reader.py                  # exporta a base SQLite do Kaggle para CSV
├── script.jl                      # análise multiesporte e gráficos em Julia
├── analysis-houses-soccer.ipynb   # análise das casas de apostas (futebol)
├── analysis-bets.ipynb            # versão final das 3 perguntas sobre casas de apostas
├── analysis-all.ipynb             # exploração inicial da base multiesporte
├── analysis-baseball.ipynb        # exploração inicial do beisebol
├── p*_*.xlsx                      # tabelas intermediárias geradas pelos notebooks
├── data/                          # bases em CSV
└── img/                           # gráficos gerados (PNG e HTML interativo)
    ├── pregame/  postgame/  strats/   # gráficos do script em Julia
    └── Vinicius/                      # gráficos dos notebooks em Python
```

## Como rodar

### 1. Clonar e instalar as dependências Python

```bash
git clone https://github.com/viniciuscosta-dev/sports-betting-odds-analysis.git
cd sports-betting-odds-analysis
python -m venv .venv
source .venv/Scripts/activate      # Windows (Git Bash); no Linux/macOS: source .venv/bin/activate
pip install -r requirements.txt
```

### 2. Notebooks de análise (Python)

Os CSVs já estão no repositório, então não é preciso coletar nada para rodar as análises:

```bash
jupyter notebook
```

Abra `analysis-houses-soccer.ipynb` ou `analysis-bets.ipynb` e rode todas as células. Os notebooks devem ser executados a partir da raiz do repositório, porque leem os arquivos em `data/`.

### 3. Análise multiesporte (Julia)

Com o [Julia](https://julialang.org/downloads/) instalado, a partir da raiz do repositório:

```bash
julia -e 'using Pkg; Pkg.add(["CSV", "DataFrames", "Plots", "StatsPlots", "Lighthouse", "PlotlyJS"])'
julia script.jl
```

Os gráficos são salvos em `img/pregame`, `img/postgame` e `img/strats`. Para gerar as versões interativas em HTML, descomente a linha `# plotly()` no início de `script.jl`.

### 4. (Opcional) Coletar os dados de novo

- **BetExplorer:** `python scraper.py` refaz a coleta e sobrescreve os CSVs em `data/`. A execução é longa (centenas de páginas) e depende da estrutura atual do site, que pode ter mudado desde 2023.
- **Base do Kaggle:** baixe o `database.sqlite` do [dataset European football](https://www.kaggle.com/datasets/sashchernuh/european-football), coloque-o em `data/` e rode:

```bash
python "sql reader.py"                       # ou: python "sql reader.py" caminho/para/database.sqlite
```

## Autores e contribuições

| Autor | Contribuições |
|---|---|
| **Pedro Hamacher** ([@PHamacher](https://github.com/PHamacher)) | Web scraper do BetExplorer para os 7 esportes (`scraper.py`), exportação da base SQLite (`sql reader.py`), montagem das bases em `data/` e análise multiesporte em Julia (`script.jl`): favoritos e zebras por esporte, lucro das estratégias naive, comparação pré e pós-jogo e matrizes de confusão (gráficos em `img/pregame`, `img/postgame` e `img/strats`). |
| **Vinicius Costa** ([@viniciuscosta-dev](https://github.com/viniciuscosta-dev)) | Análise das casas de apostas no futebol europeu em Python (`analysis-houses-soccer.ipynb`, `analysis-bets.ipynb`): lucro das estratégias naive por casa, correlação entre as odds das casas e cálculo da margem ("roubo") de cada uma, com gráficos interativos (gráficos em `img/Vinicius`, tabelas `p*_*.xlsx` e legenda das casas). Também fez a exploração inicial da base multiesporte e do beisebol (`analysis-all.ipynb`, `analysis-baseball.ipynb`). |

## Licença

O código está sob a licença [MIT](LICENSE). Os dados pertencem às suas fontes originais (veja a seção [Dados](#dados)).
