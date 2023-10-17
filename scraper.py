from selenium import webdriver
from bs4 import BeautifulSoup
import requests
import pandas as pd

def scrape(sport, country, league, season):
    return scrape_URL(f"https://www.betexplorer.com/{sport}/{country}/{league}-{season}/results/", sport, country, league, season)

def scrape_URL(URL, sport, country, league, season):
    response = requests.get(URL)
    soup = BeautifulSoup(response.text, 'html.parser')

    items = soup.find_all('a', attrs={'class':'list-tabs__item__in'})

    table_matches = soup.find('table', attrs={'class':'table-main js-tablebanner-t js-tablebanner-ntb'})
    data = []
    rows = table_matches.find_all('tr')

    data=[]
    for row in rows:
        utils = []
        cols = row.find_all('td')
        for element in cols:
            try:
                if 'data-odd' in element.attrs:
                    utils.append(element['data-odd'])
                else:
                    utils.append(element.span.span.span['data-odd'])
            except:
                utils.append(element.text)
        if utils:
            if len(utils) == 5:
                utils.insert(3, '1000.0') # esportes que não têm empate
            utils.append(sport)
            utils.append(league)
            utils.append(season)

            data.append(utils)

    df = pd.DataFrame(data,columns=["Match","Result","1","X","2","Date","Sport","League","Season"])

    class_main = [el for el in items if ('Main' in el) | ('Group Stage' in el)]
    if (len(class_main) > 0) & (('stage' in URL) == False): # não apenas playoffs
        stage = class_main[0].get('href')
        return pd.concat([df, scrape_URL(f"{URL}{stage}&month=all", sport, country, league, season)])
    else:
        return df

def scrape_sport(sport, countries, leagues, seasons):
    v = []
    for i in range(len(countries)):
        for season in seasons:
            try:
                v.append(scrape(sport, countries[i], leagues[i], season))
            except:
                print(sport, countries[i], leagues[i], season)
    return pd.concat(v)


sport = 'football'
countries = ['europe', 'europe', 'england', 'spain', 'germany', 'italy', 'france']
leagues = ['champions-league', 'champions-league-women', 'premier-league', 'laliga', 'bundesliga', 'serie-a', 'ligue-1']
seasons = [f'{year}-{year + 1}' for year in range(2013, 2023)]
df_fut = scrape_sport(sport, countries, leagues, seasons)
df_fut.to_csv('data/fut.csv')

sport = 'baseball'
countries = ['usa']
leagues = ['mlb']
seasons = [str(year) for year in range(2013, 2023)]
df_base = scrape_sport(sport, countries, leagues, seasons)
df_base.to_csv('data/base.csv')

sport = 'tennis'
countries = ["atp-singles", "atp-singles", "atp-singles", "atp-singles", "wta-singles", "wta-singles", "wta-singles", "wta-singles"]
leagues = ["wimbledon", "us-open", "australian-open", "french-open", "wimbledon", "us-open", "australian-open", "french-open"]
seasons = [str(year) for year in range(2013, 2023)]
df_ten= scrape_sport(sport, countries, leagues, seasons)
df_ten.to_csv('data/ten.csv')

sport = 'basketball'
countries = ['usa']
leagues = ['nba']
seasons = [f'{year}-{year + 1}' for year in range(2012, 2023)]
df_nba= scrape_sport(sport, countries, leagues, seasons)

sport = 'basketball'
countries = ['usa', 'world', 'world', 'world', 'world']
leagues = ['wnba', 'olympic-games', 'olympic-games-women', 'world-cup', 'world-cup-women']
seasons = [str(year) for year in range(2011, 2023)]
df_wnba= scrape_sport(sport, countries, leagues, seasons)

df_bask = pd.concat([df_nba, df_wnba])
df_bask.to_csv('data/bask.csv')

sport = 'hockey'
countries = ['usa']
leagues = ['nhl']
seasons = [f'{year}-{year + 1}' for year in range(2013, 2023)]
df_hock = scrape_sport(sport, countries, leagues, seasons)
df_hock.to_csv('data/hock.csv')

sport = 'volleyball'
countries = ['world', 'world', 'world', 'world', 'world', 'world']
leagues = ['world-league', 'world-grand-prix-women', 'olympic-games', 'olympic-games-women', 'nations-league', 'nations-league-women']
seasons = [str(year) for year in range(2012, 2023)]
df_wor = scrape_sport(sport, countries, leagues, seasons)

sport = 'volleyball'
countries = ['brazil', 'brazil', 'russia', 'turkey', 'italy', 'italy']
leagues = ['superliga', 'superliga-women', 'superleague', 'sultanlar-ligi-women', 'superlega', 'serie-a1-women']
seasons = [f'{year}-{year + 1}' for year in range(2013, 2023)]
df_nat = scrape_sport(sport, countries, leagues, seasons)

df_vol = pd.concat([df_wor, df_nat])
df_vol.to_csv('data/vol.csv')

sport = 'handball'
countries = ['world', 'world', 'world', 'world']
leagues = ['olympic-games', 'olympic-games-women', 'world-championship', 'world-championship-women']
seasons = [str(year) for year in range(2012, 2023)]
df_wor = scrape_sport(sport, countries, leagues, seasons)

sport = 'handball'
countries = ['europe', 'europe', 'germany']
leagues = ['champions-league', 'champions-league-women', 'bundesliga']
seasons = [f'{year}-{year + 1}' for year in range(2013, 2023)]
df_eur = scrape_sport(sport, countries, leagues, seasons)

df_hand = pd.concat([df_wor, df_eur])
df_hand.to_csv('data/hand.csv')

df_bei = pd.read_csv('data/base.csv')
df_bas = pd.read_csv('data/bask.csv')
df_fut = pd.read_csv('data/fut.csv')
df_han = pd.read_csv('data/hand.csv')
df_hoc = pd.read_csv('data/hock.csv')
df_ten = pd.read_csv('data/ten.csv')
df_vol = pd.read_csv('data/vol.csv')
df_all = pd.concat([df_bei, df_bas, df_fut, df_han, df_hoc, df_ten, df_vol])

df_all.to_csv('data/all_sports.csv', index = False)
