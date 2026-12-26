"""Valeurs lues dans YouTube Music une par une et gardées en mémoire (ADR 0027) : crédits
d'un titre, photo d'un artiste.

Les lectures partent en parallèle, et la réponse n'attend pas plus que `budget` secondes. Ce
qui arrive après est gardé pour la fois suivante. Les valeurs sont gardées par clé, sans lien
avec le compte qui les a demandées ; un échec n'est pas gardé : la clé est redemandée la fois
suivante."""

from collections import OrderedDict
from collections.abc import Callable, Iterable
from concurrent.futures import Executor, Future, wait
from threading import Lock

from ytmusic_server.domain.oauth import OAuthUnavailableError


class KeptLookup[V]:
    def __init__(  # noqa: PLR0913 — réglages nommés
        self,
        fetch: Callable[[str], V],
        clock: Callable[[], float],
        *,
        executor: Executor,
        budget: float,
        lifetime: float,
        capacity: int,
    ) -> None:
        self._fetch = fetch
        self._clock = clock
        self._executor = executor
        self._budget = budget
        self._lifetime = lifetime
        self._capacity = capacity
        self._kept: OrderedDict[str, tuple[V, float]] = OrderedDict()
        self._asked: dict[str, Future[V]] = {}
        self._lock = Lock()

    def __call__(self, keys: Iterable[str]) -> dict[str, V]:
        """Valeurs connues des clés `keys`, chacune demandée une fois au plus."""
        known: dict[str, V] = {}
        waiting: dict[str, Future[V]] = {}
        for key in dict.fromkeys(keys):
            kept = self._fresh(key)
            if kept is not None:
                known[key] = kept[0]
            else:
                waiting[key] = self._ask(key)
        wait(waiting.values(), timeout=self._budget)
        for key, future in waiting.items():
            if future.done() and future.exception() is None:
                known[key] = future.result()
        return known

    def _fresh(self, key: str) -> tuple[V] | None:
        """La valeur gardée, dans un tuple : une valeur `None` peut aussi être gardée."""
        with self._lock:
            entry = self._kept.get(key)
            if entry is None:
                return None
            credited, stale_at = entry
            if self._clock() < stale_at:
                return (credited,)
            del self._kept[key]
            return None

    def _ask(self, key: str) -> Future[V]:
        with self._lock:
            asked = self._asked.get(key)
            if asked is not None:
                return asked
            future = self._executor.submit(self._fetch, key)
            self._asked[key] = future
        future.add_done_callback(lambda done: self._keep(key, done))
        return future

    def _keep(self, key: str, done: Future[V]) -> None:
        with self._lock:
            self._asked.pop(key, None)
            error = done.exception()
            if error is not None:
                # YouTube Music injoignable : la clé sera redemandée.
                if not isinstance(error, OAuthUnavailableError):
                    raise error
                return
            self._kept[key] = (done.result(), self._clock() + self._lifetime)
            self._kept.move_to_end(key)
            while len(self._kept) > self._capacity:
                self._kept.popitem(last=False)
