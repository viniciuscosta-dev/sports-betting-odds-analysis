from selenium import webdriver
from bs4 import BeautifulSoup
import requests
import pandas as pd

################
URL = "https://www.betexplorer.com/soccer/england/premier-league/brighton-manchester-united/6DkGCi44/"

driver = webdriver.Chrome()
driver.get(URL)
html = driver.page_source
soup = BeautifulSoup(html, 'html.parser')
driver.quit()

table = soup.find('table', attrs={'class':"table-main h-mb15 sortable"})
rows = table.find_all('tr')

data = []
for row in rows:
    cols = row.find_all('td')
    bet = [element.text for element in cols if element.text!='']
    if len(bet)==4:
        data.append(bet)
bet_odds = pd.DataFrame(data,columns= ['Bookmaker','1','X','2'])
bet_odds
####################

def scrape(sport, country, league, season):
    return scrape_URL(f"https://www.betexplorer.com/{sport}/{country}/{league}-{season}/results/", sport, country, league, season)

def scrape_URL(URL, sport, country, league, season):
    response = requests.get(URL)
    soup = BeautifulSoup(response.text, 'html.parser')

    items = soup.find_all('a', attrs={'class':'list-tabs__item__in'})
    class_main = [el for el in items if 'Main' in el]
    if len(class_main) > 0: # e se eu já estiver em Main?
        stage = algo
        return scrape_URL()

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
            # utils.insert(esporte)
            # utils.insert(liga)
            # utils.insert(temporada)
            data.append(utils)
    return pd.DataFrame(data,columns=["Match","Result","1","X","2","Date"])
    # return pd.DataFrame(data,columns=["Match","Result","1","X","2","Date","Sport","League","Season"])



URL = "https://www.betexplorer.com/football/england/premier-league-2022-2023/results/"
URL = "https://www.betexplorer.com/volleyball/czech-republic/1-liga-women-2022-2023/results/"
URL = "https://www.betexplorer.com/baseball/usa/mlb-2021/results/"

teste = scrape(URL)
teste2 = scrape(URL)


(sport, countries, leagues) = ("tennis", ["atp-singles", "atp-singles", "atp-singles", "atp-singles"], ["wimbledon", "us-open", "australian-open", "french-open"])
(sport, countries, leagues) = ("tennis", ["wta-singles", "wta-singles", "wta-singles", "wta-singles"], ["wimbledon", "us-open", "australian-open", "french-open"])

sport = "football"
country = "england"
league = "premier-league"
season = "2022-2023"
teste = scrape(sport, country, league, season)

if sport in has_playoffs:
    items = soup.find_all('a', attrs={'class':'list-tabs__item__in'})
    # str = findfirst(x -> 'Main' in x, items)
    # find href, copia pro URL
    # return scrape() em URL alterado


<a href="?stage=vsOxxBj2" class="list-tabs__item__in">Main</a>


'Main' in soup.find_all('a', attrs={'class':'list-tabs__item__in'})[5] 

[el for el in items if 'Main' in el]

# Copa do Mundo -> só tentar e desistir se não achar o link?