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
     deckNums = mnrnd(10, deckProbs);
     
     %Select the first deck with the highest number (which will normally be
     %the high
     dS = find(deckNums == max(deckNums), 1);
     
     deckValence  = (1 - params.weight) * decks.reward(dS, i) + ...
                (params.weight) * deckHistory.punish(ds, i);
            
     %Update expentancy values to make deck selection next trial
     deckExp(dS) = (1 - params.alpha) * deckExp(dS) + ...
                    params.alpha * deckValence;
                
            
     
 end
end
