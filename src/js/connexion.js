const client = supabase.createClient(SUPABASE_URL, SUPABASE_KEY);

document.getElementById("sendLogin").addEventListener("click", async () => {
  const email = document.getElementById("inputLogin").value;
  const password = document.getElementById("inputPassword").value;
  let errorMessage = document.getElementById('errorMessage')

  const { data, error } = await client.auth.signInWithPassword({ email, password });

  if (error) {
   errorMessage.textContent = error.message
  } else {
    document.getElementById("form-connexion").hidden = true
  }
});