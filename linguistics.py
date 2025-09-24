# linguistics.py
import spacy
from typing import List
from collections import namedtuple

TokenInfo = namedtuple("TokenInfo", ["text", "lemma", "is_word"])

class LinguisticsProcessor:
    def __init__(self):
        try:
            self.nlp = spacy.load("de_core_news_sm")
            print("Modelo de linguagem (alemão) carregado.")
        except OSError:
            print("Modelo 'de_core_news_sm' não encontrado...")
            exit()

    def process_text(self, text: str) -> List[TokenInfo]:
        doc = self.nlp(text)
        processed_tokens = []
        for token in doc:
            # Rastreia qualquer token que seja alfabético
            is_word = token.is_alpha
            processed_tokens.append(
                TokenInfo(text=token.text_with_ws, lemma=token.lemma_.lower(), is_word=is_word)
            )
        return processed_tokens

# Criamos uma instância singleton para ser importada por outros módulos
processor = LinguisticsProcessor()