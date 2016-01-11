function choice = evModel(params, decks, numTrials)
 
 deck1Exp = 0
 deck2Exp = 0
 deck3Exp = 0
 deck4Exp = 0
 for i = 1:numTrials
     
     
     
     deck1Valence = (1 - params.weight ) * deckHistory.win[1] + ...
                ( params.weight ) * deckHistory.loss[1]
     
 end
end
