/// Vrai si la rétrospective de [year] peut être montrée [today], date locale
/// (US-STATS-04) : dès le 1er décembre pour l'année en cours, à tout moment
/// pour une année passée.
bool isRetrospectiveReady(int year, {required DateTime today}) =>
    year < today.year ||
    (year == today.year && today.month == DateTime.december);
