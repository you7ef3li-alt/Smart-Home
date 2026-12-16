% Smart Home Expert System
% Techniques: Production Rules (IF-THEN) + Taxonomy (is_a)

:- dynamic fact/2.

% ---------- Taxonomy ----------
is_a(climate, device).
is_a(lighting, device).
is_a(security, device).
is_a(cooling, climate).
is_a(heating, climate).
is_a(ac, cooling).
is_a(fan, cooling).
is_a(heater, heating).
is_a(lamp, lighting).
is_a(curtains, lighting).
is_a(alarm, security).
is_a(door, security).

% inherits(X, Y): X is a kind of Y (transitive)
inherits(X, Y) :- is_a(X, Y).
inherits(X, Y) :- is_a(X, Z), inherits(Z, Y).

% main category = the class directly under "device"
category(Device, Cat) :-
    inherits(Device, Cat),
    is_a(Cat, device).

% ---------- Production Rules ----------
% rule(Id, Device, Action, Conditions, Reason)
% For each device the FIRST rule that matches wins (order = priority).

% Air conditioner
rule(r1, ac, off, [smoke(yes)], 'Smoke detected: stop air circulation').
rule(r2, ac, on,  [home(yes), temp_at_least(30)], 'Someone is home and it is hot (30 C or more)').
rule(r3, ac, off, [], 'No need for the AC').

% Fan
rule(r4, fan, off, [smoke(yes)], 'Smoke detected: fan would spread the fire').
rule(r5, fan, on,  [home(yes), temp_between(25, 29)], 'Warm weather (25-29 C)').
rule(r6, fan, off, [], 'No need for the fan').

% Heater
rule(r7, heater, off, [smoke(yes)], 'Smoke detected: turn off heat sources').
rule(r8, heater, on,  [home(yes), temp_at_most(16)], 'Cold weather (16 C or less)').
rule(r9, heater, off, [], 'No need for the heater').

% Lamp
rule(r10, lamp, on,  [smoke(yes)], 'Light the way out').
rule(r11, lamp, on,  [home(yes), motion(yes), light(dark)], 'Movement in a dark room').
rule(r12, lamp, off, [], 'No need for light').

% Curtains
rule(r13, curtains, closed, [time(night)], 'Privacy at night').
rule(r14, curtains, closed, [temp_at_least(30)], 'Block the sun heat').
rule(r15, curtains, open,   [], 'Use daylight').

% Alarm
rule(r16, alarm, on,  [smoke(yes)], 'FIRE: smoke detected').
rule(r17, alarm, on,  [home(no), motion(yes)], 'INTRUDER: movement while nobody is home').
rule(r18, alarm, off, [], 'Everything is safe').

% Door
rule(r19, door, unlocked, [smoke(yes)], 'Emergency exit must be open').
rule(r20, door, locked,   [home(no)], 'Nobody is home').
rule(r21, door, locked,   [time(night)], 'Lock the door at night').
rule(r22, door, unlocked, [], 'Daytime and someone is home').

% ---------- Inference Engine ----------
holds(temp_at_least(Min)) :- fact(temp, T), T >= Min.
holds(temp_at_most(Max))  :- fact(temp, T), T =< Max.
holds(temp_between(A, B)) :- fact(temp, T), T >= A, T =< B.
holds(home(V))   :- fact(home, V).
holds(motion(V)) :- fact(motion, V).
holds(smoke(V))  :- fact(smoke, V).
holds(light(V))  :- fact(light, V).
holds(time(V))   :- fact(time, V).

all_hold([]).
all_hold([C|Cs]) :- holds(C), all_hold(Cs).

set_facts(Temp, Home, Motion, Smoke, Light, Time) :-
    retractall(fact(_, _)),
    assertz(fact(temp, Temp)),
    assertz(fact(home, Home)),
    assertz(fact(motion, Motion)),
    assertz(fact(smoke, Smoke)),
    assertz(fact(light, Light)),
    assertz(fact(time, Time)).

device(D) :- rule(_, D, _, _, _), \+ is_a(_, D).

devices(List) :- setof(D, device(D), List).

decide(Device, Category, Action, Id, Reason) :-
    devices(List),
    member(Device, List),
    once(( rule(Id, Device, Action, Conditions, Reason),
           all_hold(Conditions) )),
    category(Device, Category).
