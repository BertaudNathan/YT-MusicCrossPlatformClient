"""Résultats bruts de `YTMusic.search`, relevés sur YouTube Music (ytmusicapi 1.12.4)."""

from typing import Any

THUMB = "https://yt3.googleusercontent.com/N55arCGj=w60-h60-l90-rj"
BIG_THUMB = "https://yt3.googleusercontent.com/N55arCGj=w544-h544-l90-rj"
# Même image, demandée à la taille servie à l'app.
LARGE_THUMB = "https://yt3.googleusercontent.com/N55arCGj=w1080-h1080-l90-rj"
DAFT_PUNK = {"name": "Daft Punk", "id": "UCRr1xG_2WIDs18a6cIiCxeA"}

SONG: dict[str, Any] = {
    "category": None,
    "resultType": "song",
    "title": "Instant Crush (feat. Julian Casablancas)",
    "album": {"name": "Random Access Memories", "id": "MPREb_K8qWMWVqXGi"},
    "inLibrary": False,
    "videoId": "khnokW3Mw24",
    "videoType": "MUSIC_VIDEO_TYPE_ATV",
    "isAvailable": True,
    "duration": "5:38",
    "duration_seconds": 338,
    "artists": [DAFT_PUNK, {"name": "Julian Casablancas", "id": None}],
    "isExplicit": False,
    "feedbackTokens": {"add": "x", "remove": "y"},
    "thumbnails": [
        {"url": THUMB, "width": 60, "height": 60},
        {"url": BIG_THUMB, "width": 544, "height": 544},
    ],
}
VIDEO: dict[str, Any] = {
    "category": None,
    "resultType": "video",
    "title": "Digital Love",
    "videoId": "4whD6uAryMs",
    "videoType": "MUSIC_VIDEO_TYPE_OMV",
    "duration": None,
    "artists": [DAFT_PUNK],
    "views": "22 M",
    "thumbnails": [{"url": "https://i.ytimg.com/vi/4whD6uAryMs/hqdefault.jpg", "width": 400}],
}
ALBUM: dict[str, Any] = {
    "category": None,
    "resultType": "album",
    "title": "Random Access Memories",
    "type": "Album",
    "playlistId": "OLAK5uy_kNhM2yaBTOVwrcZJepB1C9P3-n5_Sfy5c",
    "year": "2013",
    "artists": [DAFT_PUNK],
    "browseId": "MPREb_K8qWMWVqXGi",
    "isExplicit": True,
    "thumbnails": [{"url": THUMB, "width": 60, "height": 60}],
}
ARTIST: dict[str, Any] = {
    "category": None,
    "resultType": "artist",
    "artist": "Daft Punk",
    "browseId": "UCRr1xG_2WIDs18a6cIiCxeA",
    "shuffleId": "RDAOx",
    "radioId": "RDEMx",
    "thumbnails": [{"url": THUMB, "width": 60, "height": 60}],
}
TOP_ARTIST: dict[str, Any] = {
    "category": "Top result",
    "resultType": "artist",
    "subscribers": "68,7 M auditeurs/mois",
    "artists": [DAFT_PUNK],
    "thumbnails": [{"url": THUMB, "width": 60, "height": 60}],
}
PLAYLIST: dict[str, Any] = {
    "category": None,
    "resultType": "playlist",
    "title": "daft punk",
    "itemCount": None,
    "author": "Rośliniarz",
    "browseId": "VLPLGfGJFH5ltY8",
    "thumbnails": [{"url": "https://yt3.googleusercontent.com/RhINfh6=s192", "width": 192}],
}
EPISODE: dict[str, Any] = {
    "category": None,
    "resultType": "episode",
    "title": "DJ Falcon",
    "videoId": "cNO98olJGGI",
}

# Pages bruts de `YTMusic.get_album` et `YTMusic.get_artist`, abrégées.
ALBUM_PAGE: dict[str, Any] = {
    "title": "Random Access Memories",
    "type": "Album",
    "thumbnails": [{"url": THUMB, "width": 60, "height": 60}],
    "description": "Fourth studio album.",
    "artists": [DAFT_PUNK],
    "year": "2013",
    "trackCount": 3,
    "duration_seconds": 4483,
    "audioPlaylistId": "OLAK5uy_kNhM2yaBTOVwrcZJepB1C9P3-n5_Sfy5c",
    "isExplicit": False,
    "tracks": [
        {
            "videoId": "IluRBvnYMoY",
            "title": "Give Life Back to Music",
            "artists": [DAFT_PUNK],
            "album": "Random Access Memories",
            "thumbnails": None,
            "isAvailable": True,
            "isExplicit": False,
            "videoType": "MUSIC_VIDEO_TYPE_OMV",
            "trackNumber": 1,
            "duration_seconds": 276,
        },
        {
            "videoId": None,
            "title": "Withdrawn track",
            "artists": None,
            "isAvailable": False,
            "trackNumber": 2,
        },
        {
            "videoId": "5NV6Rdv1a3I",
            "title": "Get Lucky",
            "artists": None,
            "isAvailable": True,
            "isExplicit": True,
            "trackNumber": 3,
            "duration_seconds": 369,
        },
    ],
}
ARTIST_PAGE: dict[str, Any] = {
    "name": "Daft Punk",
    "channelId": "UCRr1xG_2WIDs18a6cIiCxeA",
    "description": "French electronic music duo.",
    "thumbnails": [{"url": "https://lh3.googleusercontent.com/a=w540-h225-p-l90-rj", "width": 540}],
    "songs": {"browseId": "VLx", "results": [{**SONG, "videoType": "MUSIC_VIDEO_TYPE_ATV"}]},
    "albums": {
        "browseId": "x",
        "results": [
            {
                "title": "Random Access Memories",
                "artists": [],
                "browseId": "MPREb_K8qWMWVqXGi",
                "year": "2013",
                "isExplicit": False,
                "thumbnails": [{"url": THUMB, "width": 60}],
            },
            {"title": "Broken album", "browseId": "not an id"},
        ],
    },
    "singles": {
        "browseId": "y",
        "results": [{"title": "GLBTM", "browseId": "MPREb_X1DQ1j0PPrX", "year": "2023"}],
    },
}
