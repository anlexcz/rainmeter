# AnlexDesktop
Rainmeter pro Windows. Specifikace 1.0 schválena 22.12.2026. Stav: připraveno k AD-01, funkční skiny zatím neověřeny.

## Design
Minimalistický tmavý Anlex design, #FF3636, pozadí 70 % krytí, vlastní typografie (font vybrat v AD-01). Samostatně přemístitelné widgety, výchozí šířka 360 px, přednastavený layout.

## Odjezdy
Golemio, více nezávislých tabulí, každá pro jednu pevnou nebo více zastávek. Výchozí Sídliště Prosek. Tramvaj, autobus, metro, vlak, trolejbus, přívoz. 6 odjezdů, 360 px, 30 s. Absolutní čas i odpočet, zpoždění, stanoviště, živá/plánovaná data, ev. číslo, typ a nízkopodlažnost dle dostupnosti. Barvy PID, filtry linek a stanovišť, mimořádnosti, proklik na Odjezdník PID, ruční refresh, grafické nastavení. Sdílená cache, oddělené konfigurace.

## Dnešní směna
Google Kalendář + JSON vozáku. Linka/pořadí, čas a místo nástupu/odstupu, ev. číslo a typ vozu, BP. Před směnou odpočet, během směny časový průběh a aktuální linka/pořadí dle plánu. Po směně bez dodatečných statistik. Volno skrýt, noční směna jako celek přes půlnoc. Proklik pouze na vozák. 360 px, data 60 s, odpočty lokálně. Neznámé údaje nevymýšlet, plán není skutečnost.

## Výhled
7 následujících kalendářních dní bez dneška, pouze pracovní směny. Den, datum, linka/pořadí, nástup a odstup (časy). Kompaktní obdélníčky vedle sebe v jednom řádku pod dnešní směnou přes celou šířku, samostatný modul. Kliknutí na linku/pořadí otevře existující vozák, jinak neaktivní. Zvýraznit nejbližší směnu, ruční refresh, 360 px, 300 s. Přetečení řádku dořešit v AD-04. Podpora více směn, dělených směn a půlnoci. Nezadáno není potvrzené volno.

## Hodiny a výročí
Hodiny včetně sekund, číslice 40 px, dlouhé české datum, lokální aktualizace 1 s. Dnešní i nadcházející schválená dopravní výročí, aktualizace 3600 s. Zdroj existující evidence; počet a horizont zatím neurčeny.

## Integrace a bezpečnost
Bez integrace TramStats API, bez nového serveru, XAMPP či otevřeného PowerShellu. Golemio, Google Kalendář, Google Disk (JSON vozáků), evidence výročí. Google pouze čtení, lokální OAuth s obnovou autorizace dle možností Google. Ověřit formát kalendáře, zdroj výročí a dostupnost údajů.
Vyhledávání JSON podle kořenové složky, roku, měsíce, data a linky/pořadí; při nejednoznačnosti ověřit čas nástupu, nevybírat naslepo. Cache ID složek/souborů, automatický přechod měsíců/roků. Existující prohlížeč /vozaky; ověřit bezpečné předání JSON bez zveřejnění dat či tokenu. Bez odkazu na Google tabulku.
Cache s označením neaktuálnosti, při výpadku odjezdů nezobrazovat zavádějící odpočty. Diagnostika: čas aktualizace, výpadky, log chyb, test připojení. HTTPS. Tokeny, soukromá data, lokální konfigurace, cache a logy nikdy necommitovat. Tajné údaje mimo repo, preferovat ochranu Windows.

## Instalace
GitHub + PowerShell instalační skript, ruční git pull, záloha konfigurace před aktualizací, průvodce prvním spuštěním (Google, Golemio, widgety), při startu Windows obnovit aktivní widgety. Přednastavené rozložení, grafická konfigurace + lokální soubor. Aktualizace nesmí přepsat nastavení. Main a číslované verze.

## Roadmap a akceptace
- AD-01: struktura, sdílený design, fonty, hodiny. Načtení skinu, české datum a čas offline, průhlednost.
- AD-02: odjezdy. Jedna/více zastávek, filtry, dostupná metadata, cache, výpadky.
- AD-03: Google OAuth a kalendář. Čtení vybraného kalendáře, obnova autorizace, žádná tajemství v Gitu.
- AD-04: směny. Volno, noční/dělené směny, 7 dní, chybějící údaje, průběh.
- AD-05: vozáky. Přechod roku/měsíce, správný JSON, bezpečné otevření vieweru.
- AD-06: výročí. Dnešní a nadcházející schválené události, cache.
- AD-07: GUI. Nastavení modulů, více tabulí, zachování nastavení.
- AD-08: instalace a testy. Průvodce, záloha, ruční aktualizace, obnovení layoutu, integrační testy.

Každou etapu lokálně otestovat v Rainmeteru a dokumentovat výsledek. Další infrastrukturu nezavádět bez schválení změny rozsahu.
