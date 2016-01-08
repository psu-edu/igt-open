function choice = evModel(params, deckHistory)
 deck1Valence = (1 - params.weight ) * deckHistory.win[1] + ...
                ( params.weight ) * deckHistory.loss[1]
end
