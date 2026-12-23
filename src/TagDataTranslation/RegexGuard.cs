using System;
using System.Text.RegularExpressions;

namespace TagDataTranslation
{
    /*
      Time limit for a single pattern match. The first match also compiles the pattern, and the limit counts
      elapsed time, so it needs room for a slow or busy device.
    */
    internal static class RegexGuard
    {
        internal static readonly TimeSpan MatchTimeout = TimeSpan.FromSeconds(2);

        internal static Regex Create(string pattern) => new Regex(pattern, RegexOptions.Compiled, MatchTimeout);

        internal static bool IsMatch(Regex regex, string input) => Run(() => regex.IsMatch(input));

        internal static Match Match(Regex regex, string input) => Run(() => regex.Match(input));

        // callers handle TDTTranslationException, so a timeout must not surface as another type
        private static T Run<T>(Func<T> match)
        {
            try
            {
                return match();
            }
            catch (RegexMatchTimeoutException)
            {
                throw new TDTTranslationException("TDTTimeout");
            }
        }
    }
}
