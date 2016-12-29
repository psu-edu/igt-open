%Wrapper for the mathModel function for use w/ MindModeling
%By Chris Dancy @ Bucknell University
%For use with IGT-Open software
% Input:
%  inputMap - Contains IVs:
%   'updateChoice' - should be numbers to represent different
%    possible combinations of model choices:
%     ((DELta Update equation OR DECay Update equation) AND 
%      (trial-dependent choice rule OR trial-independent choice rule)
%   FOR EVModel
%    'c' - 'Sensitivity' parameter (the higher, the more deterministic)
%    'weight' - 'Attention to loss' parameter
%    'a' - updating or recency parameter (this is currently alpha in the
%      actual mathModel file)
%   FOR PVModel
%    'c' - 'Sensitivity' parameter (the higher, the more deterministic)
%    'lambda' - 'Loss aversion' parameter
%    'alpha' - controls shape of utility function (this is currently pAlpha
%      in the actual mathModel file)
%    'a' - updating or recency parameter (this is currently alpha in the
%      actual mathModel file)

% This function is for use w/ the exptance valence model (and the params represent that).
function dvMap = mmEVModel(obj,inputMap) 
         
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % Step 1: Get Input Varibles
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
 
    % IMPORTANT: The formal arguments here must match the IV names specified during job submission exactly, 
 
    iv1 = values(inputMap,cellstr('updateChoice'));
    iv1Num = str2num(iv1{1});
         
    iv2 = values(inputMap,cellstr('c'));
    iv2Num = str2num(iv2{1});
    
    iv3 = values(inputMap,cellstr('weight'));
    iv3Num = str2num(iv3{1});
    
    iv4 = values(inputMap,cellstr('a'));
    iv4Num = str2num(iv4{1});
 
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % Step 2: Initialize DVs
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    
    numTrials = 100;
    blocks = zeros(numTrials/20, numDecks);
    params = struct();
    params.c = iv2Num;
    params.uWeight = iv3Num;
    params.alpha = iv4Num;
 
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % Step 3: Calculate DVs
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    [maxNCards, decks] = PenaltyDist();
    blocks = mathModel(decks, maxNCards, params, 100, 1000);
 
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % Step 3: Store DVs in a container map
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
     
    % The keys must match the DV names specified during job submission exactly, but order does not matter.
        keySet={'div','sum'};
    valueSet=[div, summation];
     
    % Return DVs as a container mapping of keys to values
    dvMap = containers.Map(keySet, valueSet);
end

function mathModel(decks, maxNCards, params, numTrials, outFileName, ...
    outFileNameSubjSim, numRuns, utilFunStr, updateFunStr, choiceRuleFunStr)

 %Make sure we have the required params
 for i = (9-nargin):-1:0
     switch i
         %Default for input
         case 0
             [maxNCards, decks] = PenaltyDist();
         case 1
             maxNCards = 40;
         case 2
             %default parameters for expectancy, delta/decay, & e functions
             params.c = 0.32;
             params.uWeight = 0.35;
             params.alpha = 0.34;
         case 3
             numTrials = 100;
         case 4
             outFileName = 'simModelOut.csv';
         case 5
             outFileNameSubjSim = 'subjSimModelOut';
         case 6
             numRuns = 100;
         case 7
             %defaul expectancy utility function
             utilFunStr = 'e';
         case 8
             %default delta-learning update function
             updateFunStr = 'delta';
         case 9
             %default trial dependent choice rule
             choiceRuleFunStr = 't-d';
     end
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
 
 %Construct simulaterd subject file header string (which gives params used
 %for run)
 paramFieldNames = fieldnames(params);
 subjFileHeaderStr = strcat(paramFieldNames{1}, ':', num2str(params.(paramFieldNames{1})));
 for i=2:numel(paramFieldNames)
     subjFileHeaderStr = strcat(subjFileHeaderStr, '\t', paramFieldNames{i}, ':', num2str(params.(paramFieldNames{i})));
 end
 
 subjFileHeaderStr = strcat(subjFileHeaderStr, '\n');
 disp(subjFileHeaderStr);
 
 for k = 1:numRuns
     deckExp = zeros(1, numDecks);
     totalScore = 0;
     totalReward = 0;
     totalPunishment = 0;
     deckProbs = zeros(1, numDecks);
     nCardsSelected = zeros(1, numDecks);
     
     outFileFullNameSubjSim = fullfile('sim', strcat(outFileNameSubjSim, num2str(k), '.txt'));
     %disp(outFileFullNameSubjSim);
     outFileSubjSim = fopen(outFileFullNameSubjSim, 'w+');
     fprintf(outFileSubjSim, subjFileHeaderStr);     

     for i = 1:numTrials
         dS = 0;
         
         %Save deck expancies for this trial run
         deckExpSave(i,:) = deckExpSave(i,:) + deckExp;
         
         %calculate phi based on number of trials and user supplied (or
         % default) c parameter which (trial-dependent rule)
         if( strcmp(choiceRuleFunStr, 't-d') )
             params.phi = power((i/10), params.c);
         %trial independent choice rule (Ahn et al., 2008)
         elseif( strcmp(choiceRuleFunStr, 't-i') )
             params.phi = power(3, params.c) - 1;
         end
         
         for j = 1:numDecks
             
             %If we've selected the maximum number of cards from jth deck,
             % manually set the probability to a very low value to decrease the
             % chances of selection (or multiple selections)
             if( nCardsSelected(j) == maxNCards )
                deckProbs(j) = 0.00000001;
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
         
         currReward = decks.reward(dS, nCardsSelected(dS));
         totalReward = currReward + totalReward;
         
         currPunish = decks.punish(dS, nCardsSelected(dS));
         totalPunishment = currPunish + totalPunishment;
         
         %Update total score and (selected deck) valence
         totalScore = totalScore + currReward - currPunish;
         totalScoreSave(i) = totalScoreSave(i) + totalScore;
                 
         %calculate the deck utility (either expectancy or propsect (see
         % Ahn et. al., 2008))
         if( strcmp(utilFunStr, 'e') )
            %Deck utility using expectancy function
            deckUtil  = (1 - params.uWeight) * decks.reward(dS, nCardsSelected(dS)) ...
                            - (params.uWeight) * decks.punish(dS, nCardsSelected(dS));
         elseif (strcmp(utilFunStr, 'p'))
            netGain = (decks.reward(dS, nCardsSelected(dS)) - decks.punish(dS, nCardsSelected(dS)));
            %The prospect utility function is piecewise, where the
            % function/equation is dependent upon whether we have a net gain
            % or net loss
            % pAlpha is the prospective utility function alpha (e.g., see
            % Ahn et. al, 2008)
            if (netGain >= 0)
                deckUtil = power(netGain, params.pAlpha);
            else
                deckUtil = params.lossAversion * power(abs(netGain), params.pAlpha);
            end
         else
             disp('Invalid utility function string, exiting...');
             return
         end
                        
         if( strcmp(updateFunStr, 'delta') )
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
         
         fprintf(outFileSubjSim, '%d\t%.6f\t%.6f\t%d\t%d\t%d\t%d\t%d\n', i, -1, -1, dS, ...
									 currReward, totalReward, currPunish , totalPunishment);
     end
     
     fclose(outFileSubjSim);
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
