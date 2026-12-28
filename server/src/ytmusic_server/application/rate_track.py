"""Cas d'usage : aimer un titre, ou ne plus l'aimer, pour le compte qui présente un jeton
(US-LIBRARY-02).

Pas de vérification `tokeninfo` préalable : la requête porte le jeton à l'API YouTube Data,
qui note le titre pour son propriétaire (ADR 0018)."""

from ytmusic_server.domain.library import AccountRatings, RatingOutcome


class RateTrack:
    def __init__(self, ratings: AccountRatings) -> None:
        self._ratings = ratings

    def __call__(self, access_token: str, video_id: str, *, liked: bool) -> RatingOutcome:
        return self._ratings.rate(access_token, video_id, liked=liked)
