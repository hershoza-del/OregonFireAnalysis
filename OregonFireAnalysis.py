#importing libraries and initial csv

import os
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

df = pd.read_csv("/Users/hershoza/Downloads/fire-occurence.csv", compression="zip", low_memory=False)

#brief analysis of initial csv

print(df.shape)
print(df.info())
print(df.isnull().sum())
print(df.duplicated().sum())

#changing the initial csv

keep_cols = ["Serial", "FireYear", "Protected_Acres", "HumanOrLightning", 
             "GeneralCause", "County"]
df = df[keep_cols].copy()

df["Serial"] = pd.Categorical(df["Serial"], ordered=True)

df.loc[df["Serial"] == 122273, "County"] = "Douglas"
df.loc[df["Serial"] == 113931, "County"] = "Washington"

df = df[~df["Serial"].isin([112552, 132007, 132055])].copy()

df["FireYear"] = pd.Categorical(df["FireYear"], ordered=True)

df["GeneralCause"] = df["GeneralCause"].replace("Under Invest", "Under Investigation")

df["HumanOrLightning"] = df["HumanOrLightning"].replace("Under Invest", "Under Investigation")

df = df.rename(columns={"Serial": "Serial #", "FireYear": "Year",
                        "Protected_Acres": "Protected Acres", 
                        "HumanOrLightning": "Human/Lightning/Unknown?", "GeneralCause": "General Cause"})

#where my charts will be saved as a separate folder

folder_name = os.path.join(os.path.expanduser("~"), "oregon fire analysis charts")
os.makedirs(folder_name, exist_ok=True)

def save_path(filename):
    return os.path.join(folder_name, filename)

print(f"Charts will be saved in: {folder_name}")

#question 1 linechart graph

q1 = df.groupby("Year").size()
q1.plot(kind="line", marker="o")
plt.title("Number of fires per year")
plt.xlabel("Year")
plt.ylabel("Number of fires")
plt.ylim(bottom=0)
plt.savefig(save_path("q1_graph.png"), dpi=300, bbox_inches="tight")
plt.show()

#question 2 barchart graph

q2 = df.groupby("General Cause")["Protected Acres"].agg(["size", "sum"])
q2.columns = ["% of fires", "% of protected acres"]
q2 = q2 / q2.sum() * 100
q2.sort_values("% of fires").plot(kind="barh")
plt.title("Shares of fires and protected acres burned by causes")
plt.xlabel("Percent")
plt.ylabel("")
plt.tight_layout()
plt.savefig(save_path("q2_graph.png"), dpi=300, bbox_inches="tight")
plt.show()

#question 3 heatmap graph

q3 = df[(df["County"] != "Other State") & (df["General Cause"] != "Under Investigation")]
top10 = q3["County"].value_counts().head(10).index
q3 = q3[q3["County"].isin(top10)]
q3 = pd.crosstab(q3["County"], q3["General Cause"], normalize="index") * 100
q3 = q3.loc[top10]

plt.imshow(q3, cmap="Reds", aspect="auto")
plt.xticks(range(len(q3.columns)), q3.columns, rotation=45, ha="right")
plt.yticks(range(len(q3.index)), q3.index)
plt.colorbar(label="% of county's fires")
plt.title("Wildfire causes by Oregon county")
plt.tight_layout()
plt.savefig(save_path("q3_graph.png"), dpi=300, bbox_inches="tight")
plt.show()

#question 4 scatterplot graph

q4 = df.groupby("Year")["Protected Acres"].sum()
plt.scatter(q4.index, q4.values)
plt.yscale("log")
plt.title("Protected acres burned by year")
plt.xlabel("Year")
plt.ylabel("Protected acres burned (log scale)")
plt.savefig(save_path("q4_graph.png"), dpi=300, bbox_inches="tight")
plt.show()

#export a new csv, excel, and graphs

df.to_csv("/Users/hershoza/Downloads/OregonFireAnalysis.csv", index=False)
df.to_excel("/Users/hershoza/Downloads/OregonFireAnalysis.xlsx", index=False)