"""Text-mode edition selector for Lyd Atomic."""

from simpleline.render.prompt import Prompt
from simpleline.render.screen import InputState
from simpleline.render.containers import ListColumnContainer
from simpleline.render.widgets import CheckboxWidget, TextWidget

from pyanaconda.ui.tui.spokes import NormalTUISpoke

from com_lyd_atomic_edition.bootc import set_bootc_image
from com_lyd_atomic_edition.categories.lyd_atomic import LydAtomicCategory

__all__ = ["LydAtomicEditionTUISpoke"]

EDITIONS = {
    "1": (
        "workstation",
        "ghcr.io/lydiaperspective/lyd-atomic-workstation:latest",
        "KDE Workstation",
    ),
    "2": (
        "nvidia",
        "ghcr.io/lydiaperspective/lyd-atomic-nvidia:latest",
        "NVIDIA Workstation (Proprietary)",
    ),
    "3": (
        "nvidia-open",
        "ghcr.io/lydiaperspective/lyd-atomic-nvidia-open:latest",
        "NVIDIA Workstation (Open Driver)",
    ),
    "4": (
        "nvidia-gaming",
        "ghcr.io/lydiaperspective/lyd-atomic-nvidia-gaming:latest",
        "NVIDIA Gaming Workstation",
    ),
    "5": (
        "server",
        "ghcr.io/lydiaperspective/lyd-atomic-server:latest",
        "Server",
    ),
    "6": (
        "htpc",
        "ghcr.io/lydiaperspective/lyd-atomic-htpc:latest",
        "HTPC (Plasma Bigscreen)",
    ),
    "7": (
        "steamdeck",
        "ghcr.io/lydiaperspective/lyd-atomic-steamdeck:latest",
        "Steam Deck",
    ),
}


class LydAtomicEditionTUISpoke(NormalTUISpoke):
    """Choose the bootc image when Anaconda runs in text mode."""

    category = LydAtomicCategory

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.title = "Lyd Atomic Edition"
        self._selected = None
        self._container = None

    def setup(self, args=None):
        super().setup(args)
        # The Kickstart workstation image is only a fallback. Require an
        # explicit edition selection in the text installer too.
        self._selected = None
        return True

    def refresh(self, args=None):
        super().refresh(args)
        self._container = ListColumnContainer(columns=1)
        self.window.add_with_separator(TextWidget(
            "Select an edition to install. An internet connection is required."
        ))

        for number, (key, image, label) in EDITIONS.items():
            self._container.add(
                CheckboxWidget(
                    title="{}. {}".format(number, label),
                    completed=self._selected == key,
                ),
                callback=lambda data, selected=key: self._select(selected),
            )

        self.window.add_with_separator(self._container)
        self.window.add_with_separator(TextWidget(
            "Enter 1-7 to change the selection, then press c to continue."
        ))

    def _select(self, selected):
        self._selected = selected

    def input(self, args, key):
        if self._container.process_user_input(key):
            return InputState.PROCESSED_AND_REDRAW

        choice = key.strip()
        if choice in EDITIONS:
            self._selected = EDITIONS[choice][0]
            return InputState.PROCESSED_AND_REDRAW

        if choice.lower() == Prompt.CONTINUE:
            self.apply()
            self.execute()
            return InputState.PROCESSED_AND_CLOSE

        return super().input(args, key)

    def apply(self):
        if self._selected not in {entry[0] for entry in EDITIONS.values()}:
            raise ValueError("A Lyd Atomic edition must be selected")

        image = next(
            image for _, (key, image, _) in EDITIONS.items()
            if key == self._selected
        )
        set_bootc_image(self.data, image, self.payload)

    def execute(self):
        pass

    @property
    def completed(self):
        return self._selected in {entry[0] for entry in EDITIONS.values()}

    @property
    def mandatory(self):
        return True

    @property
    def status(self):
        return next(
            label for _, (key, _, label) in EDITIONS.items()
            if key == self._selected
        )
