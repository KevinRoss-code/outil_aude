async function loadTools() {

  const { data, error } = await client.from("tools").select('id, label, type_tools, quantity_stock, tool_references(reference, price, suppliers(name_provide))').eq("is_removed", false).order("id");
 
  if (error) {
    document.getElementById("errorMessage").textContent = error.message;
    return;
  }
  renderTools(data)
   
}

function renderTools(tools){
 
  const list = document.getElementById('toolsBody')
  //evite les doublons à la connexion
  list.replaceChildren()
  tools.forEach(element => {
    const tr = document.createElement("tr")
    const td1 = document.createElement("td")
    const td2 = document.createElement("td")
    const inputStock = document.createElement("input")
    inputStock.type = "number"
    inputStock.min = 0
    td2.append(inputStock)
    const td3 = document.createElement("td")
    const td4 = document.createElement("td")
    const td5 = document.createElement("td")
    const td6 = document.createElement("td")
    const td7 = document.createElement("td")
    const td8 = document.createElement("td")
    const td9 = document.createElement("td")

    td1.textContent= element.label
    inputStock.value= element.quantity_stock ?? ""
    td3.textContent= element.tool_references[0]?.price ?? ""
    td4.textContent= element.tool_references[0]?.reference ?? ""
    td5.textContent= element.tool_references[0]?.suppliers?.name_provide ?? ""
    td6.textContent= element.tool_references[1]?.price ?? ""
    td7.textContent= element.tool_references[1]?.reference ?? ""
    td8.textContent= element.tool_references[1]?.suppliers?.name_provide ?? ""
    td9.textContent = element.type_tools

    list.append(tr)
    tr.append(td1, td2, td3, td4, td5, td6, td7, td8, td9)
    changeStock(inputStock, element.id)
  });
  
}

function changeStock(qtyStock, id){

  
  qtyStock.addEventListener("change", async () => {
    const quantity_stock = qtyStock.value === "" ? null : Number(qtyStock.value)
    const { error } = await client
      .from("tools")
      .update({ quantity_stock })
      .eq("id", id)
    // vérifier error, comme dans loadTools
    if (error) {
      document.getElementById("errorMessage").textContent = error.message;
      return;
    }
    document.getElementById("errorMessage").textContent = ''
  });
  
}

