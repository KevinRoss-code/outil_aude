import openpyxl

classeur = openpyxl.load_workbook("../outil_aude/Liste Outillages 2025_2026.xlsx", data_only=True)
feuille = classeur.active

categorie = None

fournisseurs = set()
sql_tools = []
sql_refs = []
sql_suppliers = []

def sql_tool(designation, categorie):
    return (
        f"INSERT INTO tools (label, type_tools) VALUES ({txt(designation)}, {txt(categorie)});"
    
    )

def sql_supplier(fournisseur):
    return (
         f"INSERT INTO suppliers (name_provide) VALUES ({txt(fournisseur)});"
)

def sql_ref(designation, fournisseur, reference, prix):
    return (
        "INSERT INTO tool_references (tool_id, supplier_id, reference, price) VALUES ("
        f"(SELECT id FROM tools WHERE label = {txt(designation)}), "
        f"(SELECT id FROM suppliers WHERE name_provide = {txt(fournisseur)}), "
        f"{txt(reference)}, {round(prix, 2)});"
)

def txt(valeur):
    return "'" + str(valeur).strip().replace("'", "''") + "'"

for ligne in feuille.iter_rows(min_row=2, values_only=True):
    designation, ref1, prix1, fnr1, ref2, prix2, fnr2 = ligne

    if designation is None:
        continue
    if ref1 is None:
        categorie = designation.strip()
        continue
    sql_tools.append(sql_tool(designation, categorie))
    sql_refs.append(sql_ref(designation, fnr1, ref1, prix1))
    fournisseurs.add(fnr1)
    if fnr2 is not None:
        fournisseurs.add(fnr2)
        sql_refs.append(sql_ref(designation, fnr2, ref2, prix2))


for nom in sorted(fournisseurs):
    sql_suppliers.append(sql_supplier(nom))

    

with open("supabase/seed.sql", "w", encoding="utf-8") as f:
    f.write("\n".join(sql_suppliers + sql_tools + sql_refs) + "\n")
