// Shows each failed test on the summary page of the GitHub Actions run.
const escape = (text) =>
  String(text).replace(/%/g, '%25').replace(/\r/g, '').replace(/\n/g, '%0A');

export default async function* reporter(source) {
  if (!process.env.GITHUB_ACTIONS) return;
  for await (const { type, data } of source) {
    if (type !== 'test:fail') continue;
    const error = data.details?.error;
    // Suites fail with their tests; only the tests say why.
    if (error?.failureType === 'subtestsFailed') continue;
    const reason = error?.cause?.message ?? error?.message ?? 'bilinmiyor';
    yield `\n::error title=Kural testi::${escape(`${data.name}\n${reason}`)}\n`;
  }
}
