import pytest

from ytmusic_server.domain.playlist_edits import MAX_IMAGE_BYTES, ImageRefused, PlaylistImage

_PNG = b"\x89PNG\r\n\x1a\n" + b"\x00" * 24
_JPEG = b"\xff\xd8\xff\xe0" + b"\x00" * 24


@pytest.mark.parametrize(("content", "media_type"), [(_PNG, "image/png"), (_JPEG, "image/jpeg")])
def test_should_accept_a_png_or_a_jpeg(content: bytes, media_type: str) -> None:
    image = PlaylistImage.of(content, media_type)

    assert isinstance(image, PlaylistImage)
    assert image.media_type == media_type


@pytest.mark.parametrize(
    ("content", "media_type"),
    [
        (_PNG, "image/jpeg"),
        (_JPEG, "image/png"),
        (b"GIF89a" + b"\x00" * 24, "image/gif"),
        (b"", "image/png"),
    ],
)
def test_should_refuse_what_is_not_the_announced_png_or_jpeg(
    content: bytes, media_type: str
) -> None:
    assert PlaylistImage.of(content, media_type) == ImageRefused()


def test_should_refuse_an_image_over_2_mib() -> None:
    assert PlaylistImage.of(_PNG + b"\x00" * MAX_IMAGE_BYTES, "image/png") == ImageRefused()


def test_should_not_show_the_image_in_its_repr() -> None:
    assert "PNG" not in repr(PlaylistImage.of(_PNG, "image/png"))
