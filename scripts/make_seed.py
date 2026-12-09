import openpyxl

classeur = openpyxl.load_workbook("../outil_aude/Liste Outillages 2025_2026.xlsx", data_only=True)
feuille = classeur.active

categorie = None
fournisseurs = set()

for ligne in feuille.iter_rows(min_row=2, values_only=True):
    designation, ref1, prix1, fnr1, ref2, prix2, fnr2 = ligne

    if designation is None:
        continue
    if ref1 is None:
        categorie = designation.strip()
        continue

    fournisseurs.add(fnr1)
    if fnr2 is not None:
        fournisseurs.add(fnr2)
        
sql = []
for nom in sorted(fournisseurs):
    sql.append(f"INSERT INTO suppliers (name_provide) VALUES ('{nom}');")

with open("supabase/seed.sql", "w", encoding="utf-8") as f:
    f.write("\n".join(sql) + "\n")