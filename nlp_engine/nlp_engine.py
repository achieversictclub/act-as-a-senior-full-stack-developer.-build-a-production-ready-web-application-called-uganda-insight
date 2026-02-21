"""
Uganda Insights Sentinel Edition - NLP Engine
Luganda Sentiment Analysis Module with Custom Dictionary
"""

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from textblob import TextBlob
import uvicorn

app = FastAPI(
    title="Uganda Insights NLP Engine",
    description="Luganda Sentiment Analysis for Economic Volatility Detection",
    version="1.0.0"
)

# ============================================
// CUSTOM LUGANDA DICTIONARY
// ============================================

# Luganda words commonly used in market/economic contexts
# Translated and categorized for sentiment analysis
LUGANDA_ECONOMIC_DICTIONARY = {
    # Positive economic terms
    " bulungi": {"translation": "good", "polarity": 0.5},
    " bweny": {"translation": "big/great", "polarity": 0.4},
    " kugenda": {"translation": "to grow/increase", "polarity": 0.3},
    " kugulumusha": {"translation": "to improve", "polarity": 0.5},
    " okusinga": {"translation": "to exceed/excellent", "polarity": 0.6},
    " ekituufu": {"translation": "truth/real", "polarity": 0.2},
    " ekitiibwa": {"translation": "honor/pride", "polarity": 0.3},
    " enungi": {"translation": "good/nice", "polarity": 0.5},
    " obulungi": {"translation": "goodness", "polarity": 0.5},
    " kukola": {"translation": "to work", "polarity": 0.2},
    " ekitindo": {"translation": "plan", "polarity": 0.1},
    " ekyobufuna": {"translation": "wanted/desired", "polarity": 0.3},
    " eky'okulabirako": {"translation": "example", "polarity": 0.1},
    " kuwangula": {"translation": "to win/succeed", "polarity": 0.6},
    
    # Negative economic terms
    " birungi": {"translation": "bad", "polarity": -0.5},
    " bibi": {"translation": "bad/evil", "polarity": -0.5},
    " kugwa": {"translation": "to fall/decrease", "polarity": -0.4},
    " okudduguta": {"translation": "to worsen", "polarity": -0.6},
    " obulabe": {"translation": "danger", "polarity": -0.5},
    " ekitatule": {"translation": "problem", "polarity": -0.4},
    " ekibi": {"translation": "sin/bad thing", "polarity": -0.5},
    " obuwombe": {"translation": "poverty", "polarity": -0.6},
    " okufiirwa": {"translation": "to lack/be without", "polarity": -0.3},
    " eky'ensonga": {"translation": "matter/issue", "polarity": -0.1},
    " eky'okutakana": {"translation": "concern/problem", "polarity": -0.4},
    " enkwaso": {"translation": "hardship", "polarity": -0.7},
    " enkyukakyuka": {"translation": "change/volatility", "polarity": -0.3},
    " ekirowoozo": {"translation": "worry/concern", "polarity": -0.4},
    " ekitiisa": {"translation": "difficulty", "polarity": -0.5},
    " okusika": {"translation": "to lose", "polarity": -0.6},
    " eky'okufiirwa": {"translation": "loss", "polarity": -0.6},
    
    # Neutral/Context terms
    " ebisoko": {"translation": "market", "polarity": 0.0},
    " ensengeera": {"translation": "economy", "polarity": 0.0},
    " empeta": {"translation": "prices", "polarity": 0.0},
    " ekyapaa": {"translation": "trade", "polarity": 0.0},
    " ekyenkanyampola": {"translation": "agriculture", "polarity": 0.0},
    " ebyakunnyonnyola": {"translation": "explanation", "polarity": 0.0},
    " ebyobwangwa": {"translation": "business", "polarity": 0.0},
    " ebyakozesa": {"translation": "resources", "polarity": 0.0},
    " omusika": {"translation": "seller", "polarity": 0.0},
    " omuguzi": {"translation": "buyer", "polarity": 0.0},
    " eby'okutunda": {"translation": "goods for sale", "polarity": 0.0},
    " eky代价": {"translation": "cost/price", "polarity": 0.0},
    " ekitangaala": {"translation": "market day", "polarity": 0.0},
    " ekibira": {"translation": "forest/resource", "polarity": 0.0},
    " ensulo": {"translation": "source", "polarity": 0.0},
}

# Market-specific volatility indicators
VOLATILITY_INDICATORS = {
    "price_increase": ["gifted", "gwegomba", "gukka", "gugala"],
    "price_decrease": ["ggibwa", "gudduguna", "gube"],
    "demand_increase": ["kwetaaga", "kusaba", "kwegomba"],
    "demand_decrease": ["okufiirwa", "okulala", "okukana"],
    "shortage": ["okufiirwa", "tekiddako", "tulina"],
    "surplus": ["eneeyongedde", "naddala", "zinga"],
    "uncertainty": ["tuyimirira", "tuyiiya", "kakanye"],
    "stability": ["nemerze", "mulamu", "mirembe"],
}

# Request/Response models
class SentimentRequest(BaseModel):
    text: str
    language: str = "lug"  # 'lug' for Luganda, 'en' for English
    
class SentimentResponse(BaseModel):
    text: str
    sentiment: str
    polarity: float
    subjectivity: float
    volatility_score: float
    language: str
    detected_terms: list
    economic_indicators: list

def analyze_luganda_sentiment(text: str) -> dict:
    """
    Analyze sentiment using custom Luganda dictionary
    """
    text_lower = text.lower()
    detected_terms = []
    polarity_sum = 0
    term_count = 0
    
    # Check for Luganda dictionary matches
    for luganda_word, info in LUGANDA_ECONOMIC_DICTIONARY.items():
        if luganda_word in text_lower:
            detected_terms.append({
                "term": luganda_word,
                "translation": info["translation"],
                "polarity": info["polarity"]
            })
            polarity_sum += info["polarity"]
            term_count += 1
    
    # Check for volatility indicators
    economic_indicators = []
    for indicator_type, keywords in VOLATILITY_INDICATORS.items():
        for keyword in keywords:
            if keyword in text_lower:
                economic_indicators.append(indicator_type)
                break
    
    # Calculate final polarity
    if term_count > 0:
        base_polarity = polarity_sum / term_count
    else:
        # Fallback to TextBlob if no Luganda terms found
        blob = TextBlob(text)
        base_polarity = blob.sentiment.polarity
    
    # Adjust polarity based on volatility indicators
    volatility_modifier = 0
    if "uncertainty" in economic_indicators:
        volatility_modifier -= 0.2
    if "shortage" in economic_indicators or "price_increase" in economic_indicators:
        volatility_modifier -= 0.15
    if "stability" in economic_indicators or "surplus" in economic_indicators:
        volatility_modifier += 0.1
    
    final_polarity = max(-1, min(1, base_polarity + volatility_modifier))
    
    # Calculate subjectivity
    if term_count > 0:
        subjectivity = min(1, term_count / 10)
    else:
        blob = TextBlob(text)
        subjectivity = blob.sentiment.subjectivity
    
    # Determine sentiment category
    if final_polarity > 0.2:
        sentiment = "positive"
    elif final_polarity < -0.2:
        sentiment = "negative"
    else:
        sentiment = "neutral"
    
    # Calculate volatility score (0-100)
    # Higher score = more volatile/unpredictable
    volatility_score = abs(final_polarity) * 100
    if "uncertainty" in economic_indicators:
        volatility_score += 20
    if "shortage" in economic_indicators:
        volatility_score += 15
    volatility_score = min(100, volatility_score)
    
    return {
        "sentiment": sentiment,
        "polarity": round(final_polarity, 3),
        "subjectivity": round(subjectivity, 3),
        "volatility_score": round(volatility_score, 1),
        "detected_terms": detected_terms,
        "economic_indicators": list(set(economic_indicators))
    }

def analyze_english_sentiment(text: str) -> dict:
    """
    Analyze sentiment using TextBlob for English text
    """
    blob = TextBlob(text)
    polarity = blob.sentiment.polarity
    subjectivity = blob.sentiment.subjectivity
    
    # Determine sentiment
    if polarity > 0.2:
        sentiment = "positive"
    elif polarity < -0.2:
        sentiment = "negative"
    else:
        sentiment = "neutral"
    
    # Calculate volatility score
    volatility_score = abs(polarity) * 100
    
    return {
        "sentiment": sentiment,
        "polarity": round(polarity, 3),
        "subjectivity": round(subjectivity, 3),
        "volatility_score": round(volatility_score, 1),
        "detected_terms": [],
        "economic_indicators": []
    }

# ============================================
// API ROUTES
// ============================================

@app.get("/")
def root():
    return {
        "service": "Uganda Insights NLP Engine",
        "version": "1.0.0",
        "description": "Luganda Sentiment Analysis for Economic Volatility Detection",
        "status": "operational"
    }

@app.get("/health")
def health():
    return {"status": "healthy"}

@app.post("/analyze", response_model=SentimentResponse)
def analyze_sentiment(request: SentimentRequest):
    """
    Analyze text sentiment for economic volatility
    """
    try:
        if request.language == "lug":
            result = analyze_luganda_sentiment(request.text)
        elif request.language == "en":
            result = analyze_english_sentiment(request.text)
        else:
            raise HTTPException(
                status_code=400, 
                detail=f"Unsupported language: {request.language}. Supported: 'lug', 'en'"
            )
        
        return SentimentResponse(
            text=request.text,
            sentiment=result["sentiment"],
            polarity=result["polarity"],
            subjectivity=result["subjectivity"],
            volatility_score=result["volatility_score"],
            language=request.language,
            detected_terms=result["detected_terms"],
            economic_indicators=result["economic_indicators"]
        )
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/dictionary")
def get_dictionary():
    """
    Get the Luganda economic dictionary
    """
    return {
        "dictionary_size": len(LUGANDA_ECONOMIC_DICTIONARY),
        "entries": LUGANDA_ECONOMIC_DICTIONARY,
        "volatility_indicators": VOLATILITY_INDICATORS
    }

@app.get("/volatility/indicators")
def get_volatility_indicators():
    """
    Get economic volatility indicators
    """
    return VOLATILITY_INDICATORS

# ============================================
// MAIN
# ============================================

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)
