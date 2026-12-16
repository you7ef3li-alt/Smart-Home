"""GUI only: all the logic lives in smart_home.pl"""
import tkinter as tk
from pathlib import Path
from tkinter import ttk

from pyswip import Prolog

prolog = Prolog()
prolog.consult((Path(__file__).parent / "smart_home.pl").as_posix())

root = tk.Tk()
root.title("Smart Home Expert System")

inputs = ttk.LabelFrame(root, text="Sensors", padding=10)
inputs.pack(fill="x", padx=10, pady=10)

temp = tk.IntVar(value=32)
home = tk.StringVar(value="yes")
motion = tk.StringVar(value="yes")
smoke = tk.StringVar(value="no")
light = tk.StringVar(value="dark")
time = tk.StringVar(value="night")

ttk.Label(inputs, text="Temperature (C)").grid(row=0, column=0, sticky="w", pady=3)
ttk.Spinbox(inputs, from_=-10, to=50, textvariable=temp, width=10).grid(row=0, column=1, sticky="w")

choices = [
    ("Someone home", home, ["yes", "no"]),
    ("Motion", motion, ["yes", "no"]),
    ("Smoke", smoke, ["no", "yes"]),
    ("Room light", light, ["dark", "bright"]),
    ("Time", time, ["day", "night"]),
]
for row, (label, var, values) in enumerate(choices, start=1):
    ttk.Label(inputs, text=label).grid(row=row, column=0, sticky="w", pady=3)
    ttk.Combobox(inputs, textvariable=var, values=values, state="readonly", width=8).grid(row=row, column=1, sticky="w")

columns = ("device", "category", "action", "rule", "why")
table = ttk.Treeview(root, columns=columns, show="headings", height=7)
for name, width in zip(columns, (90, 90, 90, 50, 380)):
    table.heading(name, text=name.title())
    table.column(name, width=width, anchor="w")
message = ttk.Label(root, text="", font=("Arial", 11, "bold"))


def run():
    table.delete(*table.get_children())
    try:
        value = int(temp.get())
    except (tk.TclError, ValueError):
        message.config(text="Temperature must be a whole number", foreground="red")
        return
    list(prolog.query(
        f"set_facts({value}, {home.get()}, {motion.get()}, "
        f"{smoke.get()}, {light.get()}, {time.get()})"
    ))
    for r in prolog.query("decide(Device, Category, Action, Id, Reason)"):
        table.insert("", "end", values=(r["Device"], r["Category"], r["Action"], r["Id"], r["Reason"]))
    message.config(text="Decisions updated", foreground="green")


ttk.Button(root, text="Run Expert System", command=run).pack(pady=5)
table.pack(fill="both", expand=True, padx=10, pady=5)
message.pack(pady=5)

run()
root.mainloop()
