from dataclasses import dataclass


@dataclass(frozen=True)
class Subscale:
    name: str
    items_1_based: list[int]
    threshold: int


SUBSCALES = [
    Subscale(name="somatik", items_1_based=[1, 2, 7, 19], threshold=2),
    Subscale(name="cemas", items_1_based=[3, 4, 5], threshold=2),
    Subscale(name="depresi", items_1_based=[6, 9, 10, 14, 15, 16, 17], threshold=3),
    Subscale(name="kognitif", items_1_based=[8, 12, 13], threshold=2),
    Subscale(name="penurunan_energi", items_1_based=[8, 11, 12, 13, 18, 20], threshold=3),
]


def _get_item(answers_20: list[int], item_1_based: int) -> int:
    idx = item_1_based - 1
    return int(answers_20[idx])


def total_score(answers_20: list[int]) -> int:
    return int(sum(int(a) for a in answers_20))


def subscale_scores(answers_20: list[int]) -> dict[str, int]:
    scores: dict[str, int] = {}
    for s in SUBSCALES:
        scores[s.name] = int(sum(_get_item(answers_20, i) for i in s.items_1_based))
    return scores


def rule_based_symptoms(answers_20: list[int]) -> dict[str, bool]:
    scores = subscale_scores(answers_20)
    return {s.name: scores[s.name] >= s.threshold for s in SUBSCALES}

