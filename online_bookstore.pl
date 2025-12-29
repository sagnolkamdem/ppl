:- use_module(library(mcintyre)).
:- mc.
:- begin_lpad.

% Honest(Customer) — 70% des clients sont honnêtes
0.7::honest(C) :- customer(C).

% Kindness(Customer) — distribution uniforme 1..5
kindness(C, 1):0.2;kindness(C, 2):0.2;kindness(C, 3):0.2;kindness(C, 4):0.2;kindness(C, 5):0.2 :-
	customer(C).

% Quality(Book) — distribution uniforme 1..5
quality(B, 1):0.2;quality(B, 2):0.2;quality(B, 3):0.2;quality(B, 4):0.2;quality(B, 5):0.2 :-
	book(B).

% Recommendation(Customer, Book) — dépend de Honest, Kindness, Quality
%
% Si honnête : recommandation = Quality (avec bruit)
% Si Malhonnête : recommandation = moyenne(Quality, Kindness)

% Client honnête, Quality=1 : favorise R=1
rec_honest_q1(C, B, 1):0.6;rec_honest_q1(C, B, 2):0.25;rec_honest_q1(C, B, 3):0.1;rec_honest_q1(C, B, 4):0.04;rec_honest_q1(C, B, 5):0.01 :-
	honest(C),
	quality(B, 1).

% Client honnête, Quality=2 : favorise R=2
rec_honest_q2(C, B, 1):0.15;rec_honest_q2(C, B, 2):0.55;rec_honest_q2(C, B, 3):0.2;rec_honest_q2(C, B, 4):0.08;rec_honest_q2(C, B, 5):0.02 :-
	honest(C),
	quality(B, 2).

% Client honnête, Quality=3 : favorise R=3
rec_honest_q3(C, B, 1):0.05;rec_honest_q3(C, B, 2):0.2;rec_honest_q3(C, B, 3):0.5;rec_honest_q3(C, B, 4):0.2;rec_honest_q3(C, B, 5):0.05 :-
	honest(C),
	quality(B, 3).

% Client honnête, Quality=4 : favorise R=4
rec_honest_q4(C, B, 1):0.02;rec_honest_q4(C, B, 2):0.08;rec_honest_q4(C, B, 3):0.2;rec_honest_q4(C, B, 4):0.55;rec_honest_q4(C, B, 5):0.15 :-
	honest(C),
	quality(B, 4).

% Client honnête, Quality=5 : favorise R=5
rec_honest_q5(C, B, 1):0.01;rec_honest_q5(C, B, 2):0.04;rec_honest_q5(C, B, 3):0.1;rec_honest_q5(C, B, 4):0.25;rec_honest_q5(C, B, 5):0.6 :-
	honest(C),
	quality(B, 5).

% Recommandation finale pour client honnête
recommendation(C, B, R) :-
	rec_honest_q1(C, B, R).
recommendation(C, B, R) :-
	rec_honest_q2(C, B, R).
recommendation(C, B, R) :-
	rec_honest_q3(C, B, R).
recommendation(C, B, R) :-
	rec_honest_q4(C, B, R).
recommendation(C, B, R) :-
	rec_honest_q5(C, B, R).

% Client malhonnête : moyenne de Quality et Kindness
% Pour simplifier, on modélise toutes les combinaisons

% Malhonnête, Q=1, K variable -> moyenne ~ 1-3
rec_dishonest_q1k1(C, B, 1):0.6;rec_dishonest_q1k1(C, B, 2):0.3;rec_dishonest_q1k1(C, B, 3):0.1 :-
	 \+ honest(C),
	quality(B, 1),
	kindness(C, 1).
rec_dishonest_q1k2(C, B, 1):0.4;rec_dishonest_q1k2(C, B, 2):0.5;rec_dishonest_q1k2(C, B, 3):0.1 :-
	 \+ honest(C),
	quality(B, 1),
	kindness(C, 2).
rec_dishonest_q1k3(C, B, 1):0.2;rec_dishonest_q1k3(C, B, 2):0.5;rec_dishonest_q1k3(C, B, 3):0.3 :-
	 \+ honest(C),
	quality(B, 1),
	kindness(C, 3).
rec_dishonest_q1k4(C, B, 2):0.3;rec_dishonest_q1k4(C, B, 3):0.5;rec_dishonest_q1k4(C, B, 4):0.2 :-
	 \+ honest(C),
	quality(B, 1),
	kindness(C, 4).
rec_dishonest_q1k5(C, B, 2):0.2;rec_dishonest_q1k5(C, B, 3):0.5;rec_dishonest_q1k5(C, B, 4):0.3 :-
	 \+ honest(C),
	quality(B, 1),
	kindness(C, 5).

% Malhonnête, Q=3 (milieu), K variable -> moyenne ~ 2-4
rec_dishonest_q3k1(C, B, 1):0.2;rec_dishonest_q3k1(C, B, 2):0.5;rec_dishonest_q3k1(C, B, 3):0.3 :-
	 \+ honest(C),
	quality(B, 3),
	kindness(C, 1).
rec_dishonest_q3k2(C, B, 2):0.4;rec_dishonest_q3k2(C, B, 3):0.5;rec_dishonest_q3k2(C, B, 4):0.1 :-
	 \+ honest(C),
	quality(B, 3),
	kindness(C, 2).
rec_dishonest_q3k3(C, B, 2):0.1;rec_dishonest_q3k3(C, B, 3):0.8;rec_dishonest_q3k3(C, B, 4):0.1 :-
	 \+ honest(C),
	quality(B, 3),
	kindness(C, 3).
rec_dishonest_q3k4(C, B, 3):0.4;rec_dishonest_q3k4(C, B, 4):0.5;rec_dishonest_q3k4(C, B, 5):0.1 :-
	 \+ honest(C),
	quality(B, 3),
	kindness(C, 4).
rec_dishonest_q3k5(C, B, 3):0.2;rec_dishonest_q3k5(C, B, 4):0.5;rec_dishonest_q3k5(C, B, 5):0.3 :-
	 \+ honest(C),
	quality(B, 3),
	kindness(C, 5).

% Malhonnête, Q=5, K variable -> moyenne ~ 3-5
rec_dishonest_q5k1(C, B, 2):0.2;rec_dishonest_q5k1(C, B, 3):0.5;rec_dishonest_q5k1(C, B, 4):0.3 :-
	 \+ honest(C),
	quality(B, 5),
	kindness(C, 1).
rec_dishonest_q5k2(C, B, 3):0.3;rec_dishonest_q5k2(C, B, 4):0.5;rec_dishonest_q5k2(C, B, 5):0.2 :-
	 \+ honest(C),
	quality(B, 5),
	kindness(C, 2).
rec_dishonest_q5k3(C, B, 3):0.2;rec_dishonest_q5k3(C, B, 4):0.6;rec_dishonest_q5k3(C, B, 5):0.2 :-
	 \+ honest(C),
	quality(B, 5),
	kindness(C, 3).
rec_dishonest_q5k4(C, B, 3):0.1;rec_dishonest_q5k4(C, B, 4):0.5;rec_dishonest_q5k4(C, B, 5):0.4 :-
	 \+ honest(C),
	quality(B, 5),
	kindness(C, 4).
rec_dishonest_q5k5(C, B, 4):0.3;rec_dishonest_q5k5(C, B, 5):0.7 :-
	 \+ honest(C),
	quality(B, 5),
	kindness(C, 5).

% Malhonnête Q=2
rec_dishonest_q2k1(C, B, 1):0.4;rec_dishonest_q2k1(C, B, 2):0.5;rec_dishonest_q2k1(C, B, 3):0.1 :-
	 \+ honest(C),
	quality(B, 2),
	kindness(C, 1).
rec_dishonest_q2k2(C, B, 1):0.2;rec_dishonest_q2k2(C, B, 2):0.6;rec_dishonest_q2k2(C, B, 3):0.2 :-
	 \+ honest(C),
	quality(B, 2),
	kindness(C, 2).
rec_dishonest_q2k3(C, B, 2):0.4;rec_dishonest_q2k3(C, B, 3):0.5;rec_dishonest_q2k3(C, B, 4):0.1 :-
	 \+ honest(C),
	quality(B, 2),
	kindness(C, 3).
rec_dishonest_q2k4(C, B, 2):0.2;rec_dishonest_q2k4(C, B, 3):0.5;rec_dishonest_q2k4(C, B, 4):0.3 :-
	 \+ honest(C),
	quality(B, 2),
	kindness(C, 4).
rec_dishonest_q2k5(C, B, 3):0.4;rec_dishonest_q2k5(C, B, 4):0.5;rec_dishonest_q2k5(C, B, 5):0.1 :-
	 \+ honest(C),
	quality(B, 2),
	kindness(C, 5).

% Malhonnête Q=4
rec_dishonest_q4k1(C, B, 2):0.3;rec_dishonest_q4k1(C, B, 3):0.5;rec_dishonest_q4k1(C, B, 4):0.2 :-
	 \+ honest(C),
	quality(B, 4),
	kindness(C, 1).
rec_dishonest_q4k2(C, B, 2):0.1;rec_dishonest_q4k2(C, B, 3):0.5;rec_dishonest_q4k2(C, B, 4):0.4 :-
	 \+ honest(C),
	quality(B, 4),
	kindness(C, 2).
rec_dishonest_q4k3(C, B, 3):0.3;rec_dishonest_q4k3(C, B, 4):0.6;rec_dishonest_q4k3(C, B, 5):0.1 :-
	 \+ honest(C),
	quality(B, 4),
	kindness(C, 3).
rec_dishonest_q4k4(C, B, 3):0.1;rec_dishonest_q4k4(C, B, 4):0.6;rec_dishonest_q4k4(C, B, 5):0.3 :-
	 \+ honest(C),
	quality(B, 4),
	kindness(C, 4).
rec_dishonest_q4k5(C, B, 4):0.4;rec_dishonest_q4k5(C, B, 5):0.6 :-
	 \+ honest(C),
	quality(B, 4),
	kindness(C, 5).

% Regrouper les recommandations malhonnêtes
recommendation(C, B, R) :-
	rec_dishonest_q1k1(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q1k2(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q1k3(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q1k4(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q1k5(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q2k1(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q2k2(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q2k3(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q2k4(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q2k5(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q3k1(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q3k2(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q3k3(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q3k4(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q3k5(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q4k1(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q4k2(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q4k3(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q4k4(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q4k5(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q5k1(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q5k2(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q5k3(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q5k4(C, B, R).
recommendation(C, B, R) :-
	rec_dishonest_q5k5(C, B, R).

:- end_lpad.

% Données spécifiques : 5 livres et 5 clients

% 5 livres (personnels)
book(clean_code).         
book(deep_learning).
book(orwell_1984).
book(hacking_the_art_of_exploitation).
book(designing_data_intensive_apps). 

% 5 Clients (connaissances)
customer(pape).
customer(sagnol).
customer(hind).
customer(yamal).
customer(mario).

% Requêtes — Expected Recommendation
nb_samples(1000).

% Calcule E[Recommendation(C,B)] pour un client et livre
expected_rec_customer(C, B, E) :-
	nb_samples(N),
	findall(RP,
		(member(R, [1, 2, 3, 4, 5]),
			mc_sample(recommendation(C, B, R),
				N,
				P),
			RP is R*P),
		Products),
	sum_list(Products, E).

% Calcule E[Recommendation(B)] moyenné sur tous les clients
expected_recommendation(B, E) :-
	findall(C,
		customer(C),
		Cs),
	length(Cs, NC),
	findall(Ei,
		(member(C, Cs),
			expected_rec_customer(C, B, Ei)),
		Es),
	sum_list(Es, Total),
	E is Total/NC.

% Exécution des requêtes
run_queries :-
	writeln('  Résultats : Expected Recommendation par livre'),
	nl,
	findall(B,
		book(B),
		Books),
	forall(member(B, Books),
		(expected_recommendation(B, E),
			format('  Livre: ~w~n', [B]),
			format('    E[Recommendation] = ~4f~n', [E]),
			nl)),
	writeln('  Interpretation :'),
	writeln('  - E[Rec] proche de 3 (distributions uniformes)'),
	writeln('  - Variations dues a echantillonnage Monte Carlo').

% Requête simple pour un livre
query_book(B) :-
	format('Calcul pour ~w...~n', [B]),
	expected_recommendation(B, E),
	format('E[Recommendation(~w)] = ~4f~n', [B, E]).
