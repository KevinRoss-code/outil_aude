CREATE TABLE suppliers
(
    id INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    name_provide VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE tools
(
    id INT PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
    label VARCHAR(100) NOT NULL,
    supplier_id INT NOT NULL REFERENCES suppliers(id) ON DELETE RESTRICT,
    reference_number VARCHAR(100) NOT NULL,
    type_tools VARCHAR(100) NOT NULL,
    -- NULL = stock non renseigné
    quantity_stock INT CHECK (quantity_stock >= 0),
    -- déduit du stock : jamais saisi, donc jamais incohérent
    in_stock BOOLEAN GENERATED ALWAYS AS (quantity_stock > 0) STORED,
    -- archivage : on ne supprime jamais un article
    is_removed BOOLEAN NOT NULL DEFAULT FALSE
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
CREATE FUNCTION give_tool() RETURNS TRIGGER LANGUAGE plpgsql AS $$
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

CREATE TRIGGER trg_give_tool BEFORE INSERT ON actions_give_tools
    FOR EACH ROW EXECUTE FUNCTION give_tool();
