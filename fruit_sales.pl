% Chargement du module mcintyre pour l'inférence avec variables continues (échantillonnage Monte Carlo)
:- use_module(library(mcintyre)).

% Initialisation du moteur d'inférence 
:- mc.


:- begin_lpad.
% Variable : Subsidy (discrète)
% Prior : 30% de chance d'avoir une subvention gouvernementale
% Interprétation : la subvention réduit le coût de production
0.3::subsidy.

% Variable : Cost (continue) conditionnée par Subsidy et Harvest
% Distribution : Gaussienne (normale)
% Cas 1 : Avec subvention (subsidy = true)
%   Cost ~ Normal(mean = -0.5*H + 10, variance = 4)
%   - Pente négative (-0.5) : plus de récolte = coût plus bas
%   - Intercept = 10 : coût de base modéré
%   - Variance = 4 (écart-type = 2) : prix stables grâce à la subvention
%
% Cas 2 : Sans subvention (subsidy = false)
%   Cost ~ Normal(mean = -0.3*H + 15, variance = 9)
%   - Pente moins forte (-0.3) : effet récolte moins prononcé
%   - Intercept = 15 : coût de base plus élevé
%   - Variance = 9 (écart-type = 3) : prix plus volatils

% Coût avec subvention
cost(C, H) : gaussian(C, Mean, 4) :-
    subsidy,
    Mean is -0.5 * H + 10.

% Coût sans subvention
cost(C, H) : gaussian(C, Mean, 9) :-
    \+ subsidy,
    Mean is -0.3 * H + 15.

% Variable : Buys (discrète) conditionnée par Cost
% Formule :
%   P(Buys=true | Cost=c) = 1 - 1/(1 + exp(-(4/sqrt(2*pi))*((c-μ)/σ)))
%
% Cette fonction logistique est décroissante en c :
%   - Quand c est faible (coût bas) : probabilité d'achat élevée
%   - Quand c est élevé (coût haut) : probabilité d'achat faible
%
% Paramètres choisis :
%   μ = 8 : seuil de coût au-delà duquel l'achat devient improbable
%   σ = 3 : contrôle la "pente" de la transition
%
% Interprétation :
%   - Si Cost << 8 : P(Buys) proche de 1 (achat très probable)
%   - Si Cost >> 8 : P(Buys) proche de 0 (achat improbable)
%   - Si Cost = 8 : P(Buys) ≈ 0.5 (indécis)

% Paramètres de la fonction logistique de Buys
buy_mu(8).    % Seuil de décision
buy_sigma(3). % Pente de la fonction logistique

% Calcul de P(Buys=true | Cost=c) selon la formule
logistic_prob(C, P) :-
    buy_mu(Mu),
    buy_sigma(Sigma),
    Pi is 3.141592653589793,
    Z is (C - Mu) / Sigma,
    Coef is 4 / sqrt(2 * Pi),
    P is 1 - 1 / (1 + exp(-Coef * Z)).

% Le client achète si le coût est favorable (tirage bernoulli)
buys_given_cost(C) :-
    logistic_prob(C, P),
    P > 0,      % Évite les probabilités négatives
    P < 1,      % Évite les certitudes
    random(R),  % Tirage uniforme [0,1]
    R < P.      % Succès avec probabilité P

% Prédicat principal : le client achète pour une récolte H donnée
buys(H) :-
    cost(C, H),
    buys_given_cost(C).

:- end_lpad.

% Requeêtes — Estimation de P(Buys | Subsidy, Harvest)
% 
% Méthode : échantillonnage Monte Carlo avec mc_sample/3
% Nombre d'échantillons : 10000 pour une bonne précision

% Requêtes conditionnelles P(Buys | Subsidy=true, Harvest=H)
% 
% Note : mc_sample estime P(conjonction), donc on utilise mc_sample((subsidy, buys(H)), N, P_joint)
%        P(Buys | Subsidy=true) = P(Buys ∧ Subsidy) / P(Subsidy)
% 
% Mais comme P(Subsidy) = 0.3 est fixe, on peut aussi estimer directement par conditionnement dans le modèle.

% Nombre d'échantillons pour Monte Carlo
nb_samples(10000).

% Requête : P(Buys | Subsidy=true, Harvest=H)
query_buys_with_subsidy(H, P) :-
    nb_samples(N),
    mc_sample((subsidy, buys(H)), N, Pjoint),
    % P(Subsidy) ≈ 0.3, donc P(Buys|Subsidy) ≈ Pjoint / 0.3
    P is Pjoint / 0.3.

% Requête : P(Buys | Subsidy=false, Harvest=H)
query_buys_without_subsidy(H, P) :-
    nb_samples(N),
    mc_sample((\+ subsidy, buys(H)), N, Pjoint),
    % P(¬Subsidy) ≈ 0.7, donc P(Buys|¬Subsidy) ≈ Pjoint / 0.7
    P is Pjoint / 0.7.

% Pour les 3 valeurs de Harvest demandées : H = 2, 6, 10
% On calcule P(Buys | Subsidy=true) et P(Buys | Subsidy=false)

run_queries :-
    writeln('  Résultats : P(Buys | Subsidy, Harvest)'),
    nl,
    
    %  Harvest = 2 (petite récolte) 
    writeln('Harvest = 2 (petite récolte)'),
    query_buys_with_subsidy(2, P1_sub),
    query_buys_without_subsidy(2, P1_nosub),
    format('  Subsidy=true  : P(Buys) = ~4f~n', [P1_sub]),
    format('  Subsidy=false : P(Buys) = ~4f~n', [P1_nosub]),
    nl,
    
    %  Harvest = 6 (récolte moyenne) 
    writeln(' Harvest = 6 (récolte moyenne) '),
    query_buys_with_subsidy(6, P2_sub),
    query_buys_without_subsidy(6, P2_nosub),
    format('  Subsidy=true  : P(Buys) = ~4f~n', [P2_sub]),
    format('  Subsidy=false : P(Buys) = ~4f~n', [P2_nosub]),
    nl,
    
    %  Harvest = 10 (grande récolte) 
    writeln(' Harvest = 10 (grande récolte) '),
    query_buys_with_subsidy(10, P3_sub),
    query_buys_without_subsidy(10, P3_nosub),
    format('  Subsidy=true  : P(Buys) = ~4f~n', [P3_sub]),
    format('  Subsidy=false : P(Buys) = ~4f~n', [P3_nosub]),
    nl,
    
    writeln('  Interprétation attendue :'),
    writeln('  - P(Buys) augmente quand Harvest augmente (coût plus bas)'),
    writeln('  - P(Buys) est plus élevé avec Subsidy=true').
