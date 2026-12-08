import flet as ft

__all__ = ["AnthologyMarkdown"]


@ft.control("AnthologyMarkdown")
class AnthologyMarkdown(ft.LayoutControl):
    """
    Markdown shown in ANThology's look, following the page's light or dark theme.
    """

    value: str = ""
    """
    The Markdown text. HTML comments in it are not shown.
    """
