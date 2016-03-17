%Expectant Valence model from Stout & Busemeyer 2002
%By Chris Dancy @ Bucknell University
%For use with IGT-Open software
% Input:
%  utilFunStr is a string meant to represent the utility function that
%   should be used by model (e for expectancy or p for prospect)
%  params is a struct that contains all the parameters needed for the given
%   utility function and updating function

function evModel(decks, maxNCards, params, numTrials, outFileName, numRuns, ...
                 utilFunStr, updateFunStr )

 %Make sure we have the required params
 switch nargin
     case 0
         
     %Default params, numTrials, and outFile
     case 1
         maxNCards = 40;
         params.c = 0.32;
         params.uWeight = 0.35;
         params.alpha = 0.34;
         numTrials = 100;
         outFileName = 'evModelOut.csv';
         numRuns = 10;
         utilFunStr = 'e';
         updateFunStr = 'delta';
         choiceRuleFunStr = 't-d';
     case 2
         %default parameters for expectancy, delta/decay, & e functions
         params.c = 0.32;
         params.uWeight = 0.35;
         params.alpha = 0.34;
         numTrials = 100;
         outFileName = 'evModelOut.csv';
         numRuns = 100;
         utilFunStr = 'e';
         updateFunStr = 'delta';
         choiceRuleFunStr = 't-d';
     case 3
         numTrials = 100;
         outFileName = 'evModelOut.csv';
         numRuns = 100;
         utilFunStr = 'e';
         updateFunStr = 'delta';
         choiceRuleFunStr = 't-d';
     case 4
         outFileName = 'evModelOut.csv';
         numRuns = 100;
         utilFunStr = 'e';
         updateFunStr = 'delta';
         choiceRuleFunStr = 't-d';
     case 5
         numRuns = 100;
         utilFunStr = 'e';
         updateFunStr = 'delta';
         choiceRuleFunStr = 't-d';
     case 6
         %defaul expectancy utility function
         utilFunStr = 'e';
         updateFunStr = 'delta';
         choiceRuleFunStr = 't-d';
     case 7
         %default delta-learning update function
         updateFunStr = 'delta';
         choiceRuleFunStr = 't-d';
     case 8
         %default trial dependent choice rule
         choiceRuleFunStr = 't-d';
 end
 
 %If we have a nonsensical utilFunStr parameter, set the parameter to the
 % default
 if(~strcmp(utilFunStr, 'e') && ~strcmp(utilFunStr, 'p'))
     utilFunStr = 'e';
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
         if( strcmp(choiceRuleFun, 't-d') )
             params.phi = power((i/10), params.c);
         %trial independent choice rule (Ahn et al., 2008)
         elseif( strcmp(choiceRuleFun, 't-i') )
             params.phi = power(3, params.c) - 1;
         end
         
         for j = 1:numDecks
             
             %If we've selected the maximum number of cards from jth deck,
             % manually set the probability to a very low value to decrease the
             % chances of selection (or multiple selections)
             if( nCardsSelected(j) == maxNCards )
                deckProbs(j) = 0.000001;
             else
                deckProbs(j) = exp(deckExp(j) * params.phi);
             end
         end
         %Normalize probabilities (i.e., define the denominator and use)
         deckProbs = deckProbs / sum(deckProbs);

         %Find the deck selection (dS) based on the multinomial distribution defined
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
                 
         %calculate the deck utility (either expectancy or propsect (see
         % Ahn et. al., 2008)
         if( strcmp(utilFunStr, 'e') )
            %Deck utility using expectancy function
            deckUtil  = (1 - params.uWeight) * decks.reward(dS, nCardsSelected(dS)) ...
                            - (params.uWeight) * decks.punish(dS, nCardsSelected(dS));
         elseif( strcmp(utilFunStr, 'p') )
            netGain = (decks.reward(dS, nCardsSelected(dS)) - decks.punish(dS, nCardsSelected(dS)));
            %The prospect utility function is piecewise, where the
            %function/equation is dependent upon whether we have a net gain
            % or net loss
            % pAlpha is the prospective utility function alpha (e.g., see
            % Ahn et. al, 2008)
            if( netGain >= 0 )
                deckUtil = power(netGain, params.pAlpha);
            else
                deckUtil = params.lossAversion * power(abs(netGain), params.pAlpha);
            end
         else
             disp('Invalid utility function string, exiting...');
             return
         end
                        
         if( strcamp(updateFunStr, 'delta') )
             %Update expentancy values to make deck selection next trial
             % using delta-learning rule
             deckExp(dS) = deckExp(dS) + ...
                            params.alpha * (deckUtil - deckExp(dS));
         elseif( strcmp(updateFunStr, 'decay') )
             %Update expentancy values to make deck selection next trial
             % using decay-reinforcement rule
             deckExp(ds) = params.alpha * deckExp(ds) + deckUtil;
         else
             disp('Invalid update (utility learning) function string, exiting...');
             return
         end
         %Update deck count for proportion calculation
         deckPropSave(i, dS) = deckPropSave(i,dS) + 1;
     end
 end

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
