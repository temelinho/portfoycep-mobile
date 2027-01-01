/** What the invited person chooses at registration (K32). */
const accountTypes = {
  agent: 'Emlak danışmanı',
  property_owner: 'Müşteri veya mal sahibi',
};

const introductions = {
  agent: 'sizi emlak danışmanı olarak ekibine davet etti.',
  property_owner: 'mülklerinizi takip edebilmeniz için sizi davet etti.',
};

/** The Turkish e-mail of an invitation. Plain text, so nothing can inject HTML. */
export function invitationMessage({ email, officeName, role }) {
  return {
    to: email,
    subject: `${officeName} sizi PortföyCep'e davet etti`,
    text: `Merhaba,

${officeName}, PortföyCep uygulamasında ${introductions[role]}

Daveti görmek için:
1. PortföyCep uygulamasında "Hesap oluştur"a dokunun.
2. Hesap türü olarak "${accountTypes[role]}" seçeneğini seçin.
3. Bu e-posta adresiyle (${email}) kaydolun.
4. Adresinizi doğrulamak için size ayrıca gelen bağlantıya dokunun.
5. Ana sayfadaki daveti açıp kabul edin veya reddedin.

Bu adresle zaten hesabınız varsa giriş yapmanız yeterlidir.
Bu daveti beklemiyorsanız e-postayı dikkate almayın.
`,
  };
}
