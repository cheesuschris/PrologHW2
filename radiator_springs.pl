% Radiator Springs - FINAL SOLUTION

% Part 1: The Radiator Springs Parking Grid -----------------------------------
% 1.A. Define the Ontology

% TODO: Add unary facts for every individual in the assignment.
% Use these predicate names exactly: car, sponsor, tire_brand, hobby
% Examples (keep and extend with the rest of the individuals):
car(lightning_mcqueen).
car(doc_hudson).
car(mater).
car(sally).
car(the_king).
sponsor(rusteze).
sponsor(dinoco).
sponsor(fabulous_hudson_hornet).
sponsor(cozy_cone_motel).
sponsor(hostile_takeover_bank).
tire_brand(lightyear).
tire_brand(firestone).
tire_brand(goodyear).
tire_brand(whitewall).
tire_brand(piston_cup_spec).
hobby(racing).
hobby(coaching).
hobby(tractor_tipping).
hobby(practicing_law).
hobby(finishing_second).

%% 1.B. Extend the Ontology & Create New Rules
% TODO: Add a car_type(Car, Type) fact for each of the five cars.
% Example (keep but also add the other four):
car_type(lightning_mcqueen, racecar).
car_type(doc_hudson, hudson_hornet).
car_type(mater, tow_car).
car_type(sally, porsche_911).   
car_type(the_king, plymouth_superbird).

% TODO: Implement is_classic_car:
% True iff the car's type is hudson_hornet or plymouth_superbird.
is_classic_car(Car) :-
    car_type(Car, Type),
    member(Type, [hudson_hornet, plymouth_superbird]).
    
%% 1.C. Solve the Parking Grid Puzzle
% Translate all clues into goals inside cars_kb.
% Represent placements as h(Car, Sponsor, Tires, Hobby, pos(Row,Col)).
cars_kb(Facts) :-
    % Exactly five cars in the solution.
    length(Facts, 5),

    % TODO: Encode the puzzle constraints here:
    member(h(doc_hudson, _, _, coaching, pos(1,3)), Facts), % keep this and add the other clues!
    member(h(_, dinoco, _, _, pos(3,1)), Facts),
    member(h(mater, _, firestone, tractor_tipping, pos(3,2)), Facts),
    member(h(_, rusteze, _, _, Pos), Facts), adjacent(Pos, pos(3, 2)),
    member(h(lightning_mcqueen, _, lightyear, racing, Pos2), Facts), same_col(Pos2, pos(1, 3)),
    member(h(sally, cozy_cone_motel, whitewall, _, pos(2, 2)), Facts),

    % DONT CHANGE THIS: ensure all five named cars appear
    member(h(doc_hudson, _, _, _, _), Facts),
    member(h(mater, _, _, _, _), Facts),
    member(h(the_king, _, _, _, _), Facts),
    member(h(lightning_mcqueen, _, _, _, _), Facts),
    member(h(sally, _, _, _, _), Facts),

    % DONT CHANGE THIS: Uniqueness across dimensions (cars, sponsors, tires, hobbies, positions)
    findall(C, member(h(C,_,_,_,_), Facts), Cs), sort(Cs, SC), length(SC, 5),
    findall(S, member(h(_,S,_,_,_), Facts), Ss), sort(Ss, SS), length(SS, 5),
    findall(T, member(h(_,_,T,_,_), Facts), Ts), sort(Ts, ST), length(ST, 5),
    findall(H, member(h(_,_,_,H,_), Facts), Hs), sort(Hs, SH), length(SH, 5),
    findall(P, member(h(_,_,_,_,P), Facts), Ps), sort(Ps, SP), length(SP, 5).

% DONT CHANGE THIS: Helpers
adjacent(P1, P2) :- is_adjacent(P1, P2).
adjacent(P1, P2) :- is_adjacent(P2, P1).

is_adjacent(pos(1,1), pos(1,2)). is_adjacent(pos(1,1), pos(2,1)).
is_adjacent(pos(1,2), pos(1,3)). is_adjacent(pos(1,2), pos(2,2)).
is_adjacent(pos(1,3), pos(2,3)). is_adjacent(pos(2,1), pos(2,2)).
is_adjacent(pos(2,1), pos(3,1)). is_adjacent(pos(2,2), pos(2,3)).
is_adjacent(pos(2,2), pos(3,2)). is_adjacent(pos(2,3), pos(3,3)).
is_adjacent(pos(3,1), pos(3,2)). is_adjacent(pos(3,2), pos(3,3)).

same_row(pos(R,_), pos(R,_)).
same_col(pos(_,C), pos(_,C)).

% DONT CHANGE THIS: Optional renderer to visualize the grid
render_grid :-
    ( cars_kb(Facts) ->
        forall(between(1,3,R),
          ( forall(between(1,3,C),
              ( (member(h(Car,_,_,_,pos(R,C)), Facts)
                 -> format('~|~w~t~20+', [Car])
                 ;  format('~|~w~t~20+', ['--'])
                ))),
            nl))
    ; write('Could not find a solution to render because cars_kb/1 failed.'), nl).

% Part 2: Encoding the Movie Plot ---------------------------------------------
% Events (7 total)
% TODO: Represent each of the seven plot events using event:
% event(ID, Action, Subject, Object, Location).
% Use EXACT atoms from the assignment:
% Actions: competes_in, suffers_pit_issue, gets_lost, community_service,
%          trains_with, causes_crash, helps_finish
% Example (keep and add more):
event(e1, competes_in, lightning_mcqueen, the_king, 'Motor Speedway').
event(e2, suffers_pit_issue, lightning_mcqueen, _, 'Motor Speedway').
event(e3, gets_lost, lightning_mcqueen, _, 'route_66').
event(e4, community_service, doc_hudson, lightning_mcqueen, 'radiator_springs').
event(e5, trains_with, lightning_mcqueen, doc_hudson, 'radiator_springs').
event(e6, causes_crash, chick_hicks, the_king, 'Final Race').
event(e7, helps_finish, lightning_mcqueen, the_king, 'Final Race').

%% 2.B. Ordering and Rule
% TODO: Add precedes/2 for chronological order.
% Example (keep and expand):
precedes(e1, e2).
precedes(e2, e3).
precedes(e3, e4).
precedes(e4, e5).
precedes(e5, e6).
precedes(e6, e7).

% TODO: shows_sportsmanship/1:
% True if a character helps a victim finish after a crash event, using event and precedes.
shows_sportsmanship(Character) :-
    event(Crash, causes_crash, _, Victim, Location),
    event(Help, helps_finish, Character, Victim, Location),
    precedes(Crash, Help).
