%Expectant Valence model from Stout & Busemeyer 2002
%By Chris Dancy @ Bucknell University
%For user with IGT-Open software

function evModel(decks, maxNCards, params, numTrials, outFileName, numRuns)
 
 %Make sure we have the required params
 switch nargin
     case 0
         error('Must provide decks parameter!' + ...
         '(obtained from Penalty Function File)');
     %Default params, numTrials, and outFile
     case 1
         maxNCards = 40;
         params.c = 0.32;
         params.uWeight = 0.35;
         params.alpha = 0.34;
         numTrials = 100;
         outFileName = 'evModelOut.csv';
         numRuns = 10;
     case 2
         params.c = 0.32;
         params.uWeight = 0.35;
         params.alpha = 0.34;
         numTrials = 100;
         outFileName = 'evModelOut.csv';
         numRuns = 100;
     case 3
         numTrials = 100;
         outFileName = 'evModelOut.csv';
         numRuns = 100;
     case 4
         outFileName = 'evModelOut.csv';
         numRuns = 100;
     case 5
         numRuns = 100;
 end

 numDecks = size(decks.index, 2);
 outFile = fopen(outFileName, 'a+');
 
 %Print header for output file
 fprintf(outFile, strcat('---evModel Function output made on: ', ...
                            datestr(now), '---\r\n')); 
               
 fprintf(outFile, strcat('Trial,Average Total Score'));
 for i = 1:numDecks
    fprintf(outFile, strcat( ',Deck ', num2str(i), ' Proportion', ...
                             ',Avg Deck ', num2str(i), ' Expectancy'));
 end
 
 fprintf(outFile, '\r\n');
 deckExpSave = zeros(numTrials, numDecks);
 totalScoreSave = zeros(numTrials, 1);
 deckPropSave = zeros(numTrials, numDecks);
 for k = 1:numRuns
     deckExp = zeros(1, numDecks);
     totalScore = 0;
     deckProbs = zeros(1, numDecks);
     nCardsSelected = zeros(1, numDecks);

     for i = 1:numTrials
         dS = 0;
         
         %Save deck expancies for this trial run
         deckExpSave(i,:) = deckExpSave(i,:) + deckExp;
         
         %calculate phi based on number of trials and user supplied (or
         % default) c parameter which
         params.phi = power((i/10), params.c);
         for j = 1:numDecks
             
             %If we've selected the maximum number of cards from jth deck,
             % manually set the probability to a very low value to decrease the
             % chances of selection (or multiple selections)
             if( nCardsSelected(j) == maxNCards )
                deckProbs(j) = 0.00001;
             else
                deckProbs(j) = exp(deckExp(j) * params.phi);
             end
         end
         %Normalize probabilities (i.e., define the denominator and use)
         deckProbs = deckProbs / sum(deckProbs);

         %Find the deck selection based on the multinomial distribution defined
         % by deck probabilities.
         while( dS == 0 || nCardsSelected(dS) == maxNCards )
             deckNums = mnrnd(1, deckProbs);

             %Select the deck that was selected
             dS = find(deckNums == 1, 1);
         end
         nCardsSelected(dS) = nCardsSelected(dS) + 1;
         %Update total score and (selected deck) valence
         totalScore = totalScore + decks.reward(dS, nCardsSelected(dS)) ...
                       - decks.punish(dS, nCardsSelected(dS));
         totalScoreSave(i) = totalScoreSave(i) + totalScore;
                   
         deckValence  = (1 - params.uWeight) * decks.reward(dS, nCardsSelected(dS)) ...
                         - (params.uWeight) * decks.punish(dS, nCardsSelected(dS));

         %Update expentancy values to make deck selection next trial
         deckExp(dS) = (1 - params.alpha) * deckExp(dS) + ...
                        params.alpha * deckValence;
         deckPropSave(i, dS) = deckPropSave(i,dS) + 1;
     end
 end
 deckExpSave
 totalScoreSave = totalScoreSave / numRuns;
 
 %write results to file
 for i = 1:numTrials
     fprintf(outFile, '%i,%4.3f', i, totalScoreSave(i));
     deckPropSave(i,:) = deckPropSave(i,:) / sum(deckPropSave(i,:));
     deckExpSave(i,:) = deckExpSave(i,:) / numRuns;
     for j = 1:numDecks
             fprintf(outFile, ',%3.2f', deckPropSave(i,j));
             fprintf(outFile, ',%3.2f', deckExpSave(i,j));
     end
     fprintf(outFile, '\r\n');
 end
 fclose(outFile);
end
