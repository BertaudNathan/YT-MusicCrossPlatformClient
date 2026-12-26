from collections.abc import Callable
from concurrent.futures import Executor, Future, ThreadPoolExecutor
from threading import Event

from ytmusic_server.application.kept_lookup import KeptLookup
from ytmusic_server.domain.catalog import ArtistCredit
from ytmusic_server.domain.oauth import OAuthUnavailableError
from ytmusic_server.domain.track_credits import TrackCredits

_DAFT = TrackCredits(artists=(ArtistCredit("Daft Punk", "UCRr1xG_2WIDs18a6cIiCxeA"),))


class _Source:
    def __init__(self, failing: frozenset[str] = frozenset()) -> None:
        self.asked: list[str] = []
        self._failing = failing

    def credits(self, video_id: str) -> TrackCredits:
        self.asked.append(video_id)
        if video_id in self._failing:
            raise OAuthUnavailableError("down")
        return _DAFT


class _Now(Executor):
    """Exécute tout de suite, ou garde les tâches pour plus tard (`held`)."""

    def __init__(self, *, hold: bool = False) -> None:
        self._hold = hold
        self.held: list[tuple[Future[object], Callable[[], object]]] = []

    def submit[**P, T](self, fn: Callable[P, T], /, *args: P.args, **kwargs: P.kwargs) -> Future[T]:
        future: Future[T] = Future()
        task: Callable[[], T] = lambda: fn(*args, **kwargs)  # noqa: E731
        if self._hold:
            self.held.append((future, task))  # type: ignore[arg-type]  # Future est invariant
            return future
        self._run(future, task)
        return future

    def release(self) -> None:
        for future, task in self.held:
            self._run(future, task)
        self.held.clear()

    @staticmethod
    def _run[T](future: Future[T], task: Callable[[], T]) -> None:
        try:
            future.set_result(task())
        except Exception as error:
            future.set_exception(error)


class _Clock:
    def __init__(self) -> None:
        self.now = 0.0

    def __call__(self) -> float:
        return self.now


def _tracks(
    source: _Source,
    executor: Executor | None = None,
    clock: _Clock | None = None,
    capacity: int = 10,
) -> KeptLookup[TrackCredits]:
    return KeptLookup(
        source.credits,
        clock or _Clock(),
        executor=executor or _Now(),
        budget=0.01,
        lifetime=100.0,
        capacity=capacity,
    )


def test_should_credit_each_track_once() -> None:
    source = _Source()

    credited = _tracks(source)(["4D7u5KF7SP8", "IluRBvnYMoY", "4D7u5KF7SP8"])

    assert credited == {"4D7u5KF7SP8": _DAFT, "IluRBvnYMoY": _DAFT}
    assert source.asked == ["4D7u5KF7SP8", "IluRBvnYMoY"]


def test_should_keep_the_credits_until_they_are_stale() -> None:
    source, clock = _Source(), _Clock()
    tracks = _tracks(source, clock=clock)
    tracks(["4D7u5KF7SP8"])

    clock.now = 99.0
    tracks(["4D7u5KF7SP8"])
    assert source.asked == ["4D7u5KF7SP8"]

    clock.now = 100.0
    tracks(["4D7u5KF7SP8"])
    assert source.asked == ["4D7u5KF7SP8", "4D7u5KF7SP8"]


def test_should_leave_out_what_failed_and_ask_again_next_time() -> None:
    source = _Source(failing=frozenset({"IluRBvnYMoY"}))
    tracks = _tracks(source)

    assert tracks(["4D7u5KF7SP8", "IluRBvnYMoY"]) == {"4D7u5KF7SP8": _DAFT}
    tracks(["IluRBvnYMoY"])
    assert source.asked.count("IluRBvnYMoY") == 2


def test_should_answer_within_its_budget_and_keep_what_comes_later() -> None:
    source, executor = _Source(), _Now(hold=True)
    tracks = _tracks(source, executor)

    assert tracks(["4D7u5KF7SP8"]) == {}
    assert tracks(["4D7u5KF7SP8"]) == {}
    assert len(executor.held) == 1, "the track is asked once while in flight"

    executor.release()
    assert tracks(["4D7u5KF7SP8"]) == {"4D7u5KF7SP8": _DAFT}


def test_should_forget_the_oldest_credits_when_full() -> None:
    source = _Source()
    tracks = _tracks(source, capacity=1)
    tracks(["4D7u5KF7SP8"])
    tracks(["IluRBvnYMoY"])

    tracks(["4D7u5KF7SP8"])

    assert source.asked == ["4D7u5KF7SP8", "IluRBvnYMoY", "4D7u5KF7SP8"]


def test_should_wait_for_a_real_pool() -> None:
    started = Event()

    class _Slow(_Source):
        def credits(self, video_id: str) -> TrackCredits:
            started.set()
            return super().credits(video_id)

    with ThreadPoolExecutor(max_workers=2) as pool:
        tracks = KeptLookup(
            _Slow().credits, _Clock(), executor=pool, budget=5.0, lifetime=100.0, capacity=10
        )
        assert tracks(["4D7u5KF7SP8"]) == {"4D7u5KF7SP8": _DAFT}
    assert started.is_set()


def test_should_keep_a_missing_value_too() -> None:
    asked: list[str] = []

    def portrait(artist_id: str) -> None:
        asked.append(artist_id)

    lookup = KeptLookup(
        portrait, _Clock(), executor=_Now(), budget=0.01, lifetime=100.0, capacity=10
    )
    lookup(["UCRr1xG_2WIDs18a6cIiCxeA"])

    assert lookup(["UCRr1xG_2WIDs18a6cIiCxeA"]) == {"UCRr1xG_2WIDs18a6cIiCxeA": None}
    assert asked == ["UCRr1xG_2WIDs18a6cIiCxeA"]
