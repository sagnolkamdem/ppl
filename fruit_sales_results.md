Logs du programme : 

swipl -l fruit_sales.pl
Welcome to SWI-Prolog (threaded, 64 bits, version 9.2.9)
SWI-Prolog comes with ABSOLUTELY NO WARRANTY. This is free software.
Please run ?- license. for legal details.

For online help and background, visit https://www.swi-prolog.org
For built-in help, use ?- help(Topic). or ?- apropos(Word).

?- run_queries.
  Résultats : P(Buys | Subsidy, Harvest)

 Harvest = 2 (petite récolte) 
  Subsidy=true  : P(Buys) = 0.3913
  Subsidy=false : P(Buys) = 0.0810

 Harvest = 6 (récolte moyenne) 
  Subsidy=true  : P(Buys) = 0.5930
  Subsidy=false : P(Buys) = 0.1260

 Harvest = 10 (grande récolte) 
  Subsidy=true  : P(Buys) = 0.7830
  Subsidy=false : P(Buys) = 0.1884

  Interprétation attendue :
  - P(Buys) augmente quand Harvest augmente (coût plus bas)
  - P(Buys) est plus élevé avec Subsidy=true

  Interprétation attendue :
  - P(Buys) augmente quand Harvest augmente (coût plus bas)
  - P(Buys) est plus élevé avec Subsidy=true
true.


Analyse des résultats :

Les résultats sont cohérents avec la structure du réseau bayésien :

1) Effet de harvest sur P(Buys) :
   - Plus Harvest est grand, plus le coût est bas (pente négative dans Cost)
   - Plus le coût est bas, plus P(Buys) est élevé
   - On observe bien : 0.39 → 0.59 → 0.78 (avec subvention)
   - Et : 0.08 → 0.13 → 0.19 (sans subvention)

2) Effet de subsidy sur P(Buys) :
   - Avec subvention : coût plus bas (intercept 10 vs 15)
   - P(Buys|Subsidy=true) >> P(Buys|Subsidy=false) pour tout H
   - Ratio environ 4-5x plus élevé avec subvention

3) Paramètres utilisés :
   - P(Subsidy) = 0.3
   - Cost|Subsidy=true,H ~ N(-0.5*H+10, 4)
   - Cost|Subsidy=false,H ~ N(-0.3*H+15, 9)
   - P(Buys|Cost=c) = 1 - 1/(1+exp(-(4/sqrt(2π))*((c-8)/3)))
