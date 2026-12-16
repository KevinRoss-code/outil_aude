const client = supabase.createClient(SUPABASE_URL, SUPABASE_KEY);

const $ = (id) => document.getElementById(id);

function showLogin() {
  $("app").hidden = true;
  $("loginForm").hidden = false;
}

function showApp() {
  $("loginForm").hidden = true;
  $("app").hidden = false;
  loadTools();
}

$("loginButton").addEventListener("click", async () => {
  const email = $("loginEmail").value;
  const password = $("loginPassword").value;

  const { error } = await client.auth.signInWithPassword({ email, password });

  if (error) {
    $("errorMessage").textContent = error.message;
  } else {
    $("errorMessage").textContent = "";
    $("loginPassword").value = "";
    showApp();
  }
});

$("logoutButton").addEventListener("click", async () => {
  const { error } = await client.auth.signOut();

  if (error) {
    $("errorMessage").textContent = error.message;
  }
  showLogin();
});

async function init() {
  const { data } = await client.auth.getSession();
  data.session ? showApp() : showLogin();
}

init();
