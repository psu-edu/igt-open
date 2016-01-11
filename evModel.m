function choice = evModel(params, decks, numTrials)
 
 deckExp = zeros(1, size(decks.index, 2));
 for i = 1:numTrials
     %Determine deck probs based on expectancy
     deckProbs = size(deckExp, 2);
     for j = 1:size(deckExp, 2)
         deckProbs(j) = exp(deckExp(j) * params.phi);
     end
     
     %Find random numbers from a multinomial distribution based on the
     %number of decks
     deckNums = mnrnd(1000, deckProbs);
     
     %Select the first deck with the highest number (which will normally be
     %the high
     deckSelection = find(deckNums == max(deckNums, 1));
     deck1Valence = (1 - params.weight ) * deckHistory.win[1] + ...
                ( params.weight ) * deckHistory.loss[1];
            
     %Update expentancy values to make deck selection next trial
     
 end
end
