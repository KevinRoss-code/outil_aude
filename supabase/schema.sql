CREATE TABLE suppliers
(
    id INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    name_provide VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE tools
(
    id INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    label VARCHAR(100) NOT NULL,
    type_tools VARCHAR(100) NOT NULL,
    -- NULL = stock non renseigné
    quantity_stock INT CHECK (quantity_stock >= 0),
    -- déduit du stock : jamais saisi, donc jamais incohérent
    in_stock BOOLEAN GENERATED ALWAYS AS (quantity_stock > 0) STORED,
    -- archivage : on ne supprime jamais un article
    is_removed BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE tool_references
(
    id INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    tool_id INT NOT NULL REFERENCES tools(id) ON DELETE RESTRICT,
    supplier_id INT NOT NULL REFERENCES suppliers(id) ON DELETE RESTRICT,
    reference VARCHAR(100) NOT NULL,
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    UNIQUE (tool_id, supplier_id)
);

CREATE TABLE technicians
(
    id INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    name_technician VARCHAR(100) NOT NULL
);

CREATE TABLE actions_give_tools
(
    id INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    technician_id INT NOT NULL REFERENCES technicians(id) ON DELETE RESTRICT,
    tool_id INT NOT NULL REFERENCES tools(id) ON DELETE RESTRICT,
    give_at DATE NOT NULL DEFAULT CURRENT_DATE,
    quantity_give INT NOT NULL CHECK (quantity_give > 0),
    comments VARCHAR(200)
);

-- Un CHECK ne voit que sa propre ligne : le contrôle du stock passe par un trigger.
CREATE OR REPLACE FUNCTION give_tool() RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    UPDATE tools
       SET quantity_stock = quantity_stock - NEW.quantity_give
     WHERE id = NEW.tool_id
       AND NOT is_removed
       AND quantity_stock >= NEW.quantity_give;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Stock insuffisant, inconnu ou article archivé (tool_id %)', NEW.tool_id;
    END IF;
    RETURN NEW;
END $$;

ALTER TABLE actions_give_tools ENABLE ROW LEVEL SECURITY;
ALTER TABLE tool_references ENABLE ROW LEVEL SECURITY;
ALTER TABLE technicians ENABLE ROW LEVEL SECURITY;
ALTER TABLE tools ENABLE ROW LEVEL SECURITY;
ALTER TABLE suppliers ENABLE ROW LEVEL SECURITY;

CREATE TRIGGER trg_give_tool BEFORE INSERT ON actions_give_tools
    FOR EACH ROW EXECUTE FUNCTION give_tool();

CREATE POLICY "lister les outils"
    ON tools FOR SELECT
    to authenticated
    USING (true);

CREATE POLICY "ajouter outil"
    ON tools FOR INSERT
    to authenticated
    WITH CHECK (true);

CREATE POLICY "modifier outil"
    ON tools FOR UPDATE
    to authenticated
    USING (true)
    WITH CHECK (true);

CREATE POLICY "lister les références"
    ON tool_references FOR SELECT
    to authenticated
    USING (true);

CREATE POLICY "ajouter références"
    ON tool_references FOR INSERT
    to authenticated
    WITH CHECK (true);

CREATE POLICY "modifier références"
    ON tool_references FOR UPDATE
    to authenticated
    USING (true)
    WITH CHECK (true);

CREATE POLICY "lire des ligne dans give to"
    ON actions_give_tools FOR SELECT
    to authenticated
     USING (true);

CREATE POLICY "Creer des ligne dans give to"
    ON actions_give_tools FOR INSERT
    to authenticated
    WITH CHECK (true);

CREATE POLICY "Lister les techniciens"
    ON technicians FOR SELECT
    to authenticated
     USING (true);

CREATE POLICY "Ajouter technicien"
    ON technicians FOR INSERT
    to authenticated
    WITH CHECK (true);

CREATE POLICY "Modifier technicien"
    ON technicians FOR UPDATE
    to authenticated
    USING (true)
    WITH CHECK (true);

CREATE POLICY "Lister les fournisseurs"
    ON suppliers FOR SELECT
    to authenticated
    USING (true);

CREATE POLICY "Ajouter un fournisseur"
    ON suppliers FOR INSERT
    to authenticated
    WITH CHECK (true);

CREATE POLICY "Modifier fournisseur"
    ON suppliers FOR UPDATE
    to authenticated
    USING (true)
    WITH CHECK (true);


GRANT SELECT, INSERT, UPDATE ON tools TO authenticated;
GRANT SELECT, INSERT, UPDATE ON tool_references TO authenticated;
GRANT SELECT, INSERT, UPDATE ON suppliers TO authenticated;
GRANT SELECT, INSERT, UPDATE ON technicians TO authenticated;
GRANT SELECT, INSERT ON actions_give_tools TO authenticated;
