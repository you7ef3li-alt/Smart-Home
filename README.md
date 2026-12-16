# Smart Home Expert System

A small educational expert system that turns simulated sensor readings into smart home device recommendations. A Python desktop interface collects the inputs, while a Prolog knowledge base applies prioritized rules and explains each decision.

## Project at a glance

- **Python + Tkinter** provide the desktop interface.
- **PySwip** connects the interface to **SWI-Prolog**.
- **Production rules** map sensor conditions to device actions.
- **Taxonomy rules** organize devices into categories through transitive `is_a` relationships.
- Results include each device, its category, the selected action, the rule ID, and an explanation.

## System architecture

```mermaid
flowchart LR
    Inputs["Sensor controls<br/>temperature, occupancy, motion,<br/>smoke, room light, time"]
    GUI["Tkinter interface<br/>app.py"]
    Bridge["PySwip bridge"]
    Facts["Update Prolog facts"]
    Engine["Evaluate prioritized<br/>production rules"]
    Taxonomy["Infer device categories<br/>with is_a / inherits"]
    Results["Results table<br/>action, rule ID, reason"]

    Inputs --> GUI --> Bridge --> Facts --> Engine --> Taxonomy --> Results
```

## Rule evaluation

Each device has an ordered list of rules. The first rule whose conditions match determines that device's action and explanation.

```mermaid
flowchart TD
    Start([Run expert system]) --> Facts["Store current sensor readings"]
    Facts --> Device["Select next device"]
    Device --> Rule["Check its rules in file order"]
    Rule --> Match{"Do the conditions match?"}
    Match -- No --> Next["Check the next rule"]
    Next --> Rule
    Match -- Yes --> Decision["Keep action, rule ID, and reason"]
    Decision --> More{"More devices?"}
    More -- Yes --> Device
    More -- No --> Show["Display all decisions"]
    Show --> End([Done])
```

## Device taxonomy

```mermaid
flowchart TD
    device --> climate
    device --> lighting
    device --> security
    climate --> cooling
    climate --> heating
    cooling --> ac
    cooling --> fan
    heating --> heater
    lighting --> lamp
    lighting --> curtains
    security --> alarm
    security --> door
```

For example, the system can infer that `ac` is a `climate` device through the chain `ac → cooling → climate → device`.

## Devices and example behavior

| Device | Example behavior |
|---|---|
| Air conditioner | Turns on when someone is home and the temperature is at least 30°C; turns off if smoke is detected |
| Fan | Turns on for warm weather from 25–29°C; turns off if smoke is detected |
| Heater | Turns on at 16°C or below when someone is home; turns off if smoke is detected |
| Lamp | Turns on for movement in a dark room or when smoke is detected |
| Curtains | Close at night or when the temperature reaches 30°C |
| Alarm | Turns on for smoke or movement while nobody is home |
| Door | Unlocks for a smoke emergency; otherwise follows absence and nighttime rules |

### Example scenarios

| Scenario | Inputs | Selected actions |
|---|---|---|
| Hot night | 32°C, someone home, dark room, night | AC on, lamp on, curtains closed, door locked |
| Smoke detected | `smoke = yes` | AC, fan, and heater off; lamp and alarm on; door unlocked |
| Movement while away | `home = no`, `motion = yes` | Alarm on, door locked |
| Cold weather | 12°C, someone home, no smoke | Heater on |

## Requirements

- Python 3.9 or newer
- [SWI-Prolog](https://www.swi-prolog.org/download/stable) installed and available on `PATH`
- PySwip
- Tkinter (usually included with Python on Windows)

## Install and run

Open a terminal in the project folder, install PySwip, and launch the interface:

```bash
python -m pip install pyswip
python app.py
```

Change the sensor values in the **Smart Home Expert System** window, then select **Run Expert System** to refresh the results.

## Project files

```text
SmartHome/
├── app.py          # Tkinter interface and PySwip integration
├── smart_home.pl   # Taxonomy, production rules, and inference engine
└── README.md       # Project overview and setup guide
```

## Notes

This is an educational prototype. It displays recommendations in the interface and does not connect to or control physical home devices.

