/**
 * Bir kullanıcıya admin yetkisi verir / alır.
 *
 *   cd firebase/functions
 *   export GOOGLE_APPLICATION_CREDENTIALS=/yol/serviceAccountKey.json
 *   node scripts/set-admin.js kullanici@ornek.com          # admin yap
 *   node scripts/set-admin.js kullanici@ornek.com --remove # yetkiyi al
 *
 * Servis hesabı anahtarını ASLA repoya koyma (.gitignore bunu engeller).
 * Kullanıcı yetkinin devreye girmesi için uygulamadan çıkıp tekrar girmelidir.
 */
const { initializeApp } = require("firebase-admin/app");
const { getAuth } = require("firebase-admin/auth");

async function main() {
  const email = process.argv[2];
  const remove = process.argv.includes("--remove");
  if (!email) {
    console.error("Kullanım: node scripts/set-admin.js <e-posta> [--remove]");
    process.exit(1);
  }
  initializeApp();
  const user = await getAuth().getUserByEmail(email);
  await getAuth().setCustomUserClaims(user.uid, remove ? { admin: null } : { admin: true });
  console.log(`${email} (${user.uid}) → admin: ${!remove}`);
}

main().catch((e) => {
  console.error(e.message);
  process.exit(1);
});
