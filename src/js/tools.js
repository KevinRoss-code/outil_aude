async function loadTools() {
  const { data, error } = await client.from("tools").select("*");

  if (error) {
    document.getElementById("errorMessage").textContent = error.message;
    return;
  }
  console.log(data);
}
