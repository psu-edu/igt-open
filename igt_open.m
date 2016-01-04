%%****
   %This code was written by Christopher L. Dancy II while he was at Penn State,
   %University Park working on his PhD in IST (CogSci/AI focus).
   
   %Copyright 2016 Christopher L. Dancy II
%    This program is free software: you can redistribute it and/or modify
%     it under the terms of the GNU General Public License as published by
%     the Free Software Foundation, either version 3 of the License, or
%     (at your option) any later version.
% 
%     This program is distributed in the hope that it will be useful,
%     but WITHOUT ANY WARRANTY; without even the implied warranty of
%     MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
%     GNU General Public License for more details.
% 
%     You should have received a copy of the GNU General Public License
%     along with this program.  If not, see <http://www.gnu.org/licenses/>.
%%****

%%The current maintainer of the code is Chris Dancy @ Bucknell University
%  - christopher.dancy@bucknell.edu

%This "clean" version of the code needs to be tested more, so if you find
%any error, please let me know and I likely can fix it fast (or let
%me know if you actually have already fixed the problem

%I do not pretend that this code is currently optimized, but I hope to
%continuously improve it and if you have any suggestions, let me know.

% This code is the implementation of IGT from Bechara et al(2000) paper:
% "Characterization of the decision-making deficit of patients with ventromedial prefrontal cortex lesions"

%The visual stimuli used in the experiment that this was originally created
%for are from the IAPS and the numbers of the specific pictures used can be
%currently found in the dissertation that describes that work (this will
%likely be updated in the future to account for any related pubs). Chris
%Dancy's Dissertation can be found at http://www.etd.psu.edu/

%This code assumes you have the psychtoolbox library setup to run w/ Matlab
%(or Octave)

%This is written for a windows system, but should work with Linux also (If
%you use it and can't get it to work, please let me know and I will try to
%get you the older linux version I wrote previously).

%Modified waiting to use waitsecs command

%For parsing Serial Data the serial input (written from program to
%eye-tracker and relayed w/ data) code is as follows:
%0: Intertrial Break
%1-100: Trial Start/Num
 %trial 68 is instead marked with 250 (to avoid some ambiguities
 %associated with the ISCAN eye-tracker)
%251:Selected deck marked
%252:Subliminal stimuli or flashed gray background presented
%253:Reward & Loss presented
%254:Intertrial break
%255:IGT Finished

%This function can also be used with the ACT-R JSON Module to communicate
%during the task. (The older Linux version does not currently contain this
%functionality)

% Group 1 is Negative images, 2 is Neutral, 3 is Positive (Using defaullt
%  settings)
% mORf (Male or Female) 'm' - Male, 'f' - Female
% penaltyFunStr - A string that specifies the function name for the penalty
%  distrbution desired for each deck
% igtHomeDir - directory for IGT function files
% imageDir - directory with images used for decks and/or images presented
%  with decks
% breaksLength = [Deck-phase length, Rew/Loss-phase length, Trial break
%  length] OR [Deck-phase length, Rew/Loss-phase length, Trial break
%  length, Stimulus-Presentation Length]
% comPort - Used if one wishes to connect to eye-tracker
% simulation - 1 or 0 representing true or false (respectively)
% numTrials - Specifies the trial at which the experiment should halt before 
%  running (defaults to 101)
% 101)

%%Finished
% -Multi-deck functionality added (reflected implicitly in Penalty Function)
%  Images must reflect # of decks (see sample images or manual for an
%  example)

%%In progress
% -GUI front-end

%%To do:
%   -Update MarkSelectedDeck to reflect the option of 1-9 decks
%   -Think about loading all textures into struct at once at beginning
%of game and then just pass that struct to relevant functions
%   -Add more penalty function files
function igt_open(group, sid, savePath, mORf, penaltyFunStr, igtHomeDir, ...
                   imageDir, breaksLength, comPort, simulation, numTrials)
    deckAColor = '';
    deckBColor = '';
    deckCColor = '';
    deckDColor = '';
    
    disp(nargin)
    disp(breaksLength)
    
    %Set default values for missing required parameters
    switch nargin
        case 0
            group = 1;
            sid = '999';
            savePath = '';
            mORf = 'm';
            penaltyFunStr = 'PenaltyDist';
            igtHomeDir = '.';
            imageDir = 'images';
            breaksLength = [0,0,0];
        case 1
            sid = '999';
            savePath = 'save';
            mORf = 'm';
            penaltyFunStr = 'PenaltyDist';
            igtHomeDir = '.';
            imageDir = 'images';
            breaksLength = [0,0,0];
        case 2
            savePath = '';
            mORf = 'm';
            penaltyFunStr = 'PenaltyDist';
            igtHomeDir = '.';
            imageDir = 'images';
            breaksLength = [0,0,0];
        case 3
            mORf = 'm';
            penaltyFunStr = 'PenaltyDist';
            igtHomeDir = '.';
            imageDir = 'images';
            breaksLength = [0,0,0];
        case 4
            penaltyFunStr = 'PenaltyDist';
            igtHomeDir = '.';
            imageDir = 'images';
            breaksLength = [0,0,0];
        case 5
            igtHomeDir = '.';
            imageDir = 'images';
            breaksLength = [0,0,0];
        case 6
            imageDir = 'images';
            breaksLength = [0,0,0];
        case 7
            breaksLength = [0,0,0];
    end
        
    
    penaltyFun = str2func(penaltyFunStr);
    
    if((length(breaksLength) == 3 || length(breaksLength) == 4))
        dPLength = breaksLength(1);
        rlPLength = breaksLength(2);
        tBPLength = breaksLength(3);
        if( length(breaksLength) == 4 )
            sPLength = breaksLength(4);
        else
            sPLength = 0;
        end
    end
    
    if(exist('simulation', 'var') && simulation)
        maxComponents = 0;
        myPort = -1;
        socketID = pnet('tcpsocket', 8088);
        modelCommID = -1;
        IGTMsg = '';
        disp('SIM!!!');
        %wait for IGT model to connect
        while( modelCommID == -1 )
            modelCommID = pnet(socketID, 'tcplisten');
        end
    else
        simulation = 0;
        modelCommID = -1;
    end
    KbName('UnifyKeyNames');
    cd(igtHomeDir);
    %give decks the penalty distribution
    [maxCards, decks] = penaltyFun();
    
    subjFile = fopen(fullfile(savePath, strcat(mORf,'-', num2str(group), '-', num2str(sid),'.txt')), 'w');
    serialFile = fopen(fullfile(savePath, 'Serial-', strcat(mORf, '-', num2str(group), '-', num2str(sid),'.txt')), 'w');
    [wPtr, wRect] = InitScreen(simulation);
    Screen('Preference', 'VBLTimestampingMode', 1);
    global meanLum;
    meanLum = 0;
    
    if(~exist('simulation', 'var') || isempty(simulation) || ~simulation)
        if(exist('comPort', 'var') && comPort)
            [numDataOut maxComponents myPort] = SetupEyeTracker(wPtr, comPort);
        else
            maxComponents = 0;
            myPort = 0;
        end
    end
    
    if( ~simulation )
        %First we Calibrate
        %Calibrate(wPtr);
    
        %Give the user instructions
        %Instructions(wPtr);	

        %We practice before starting the game
        %PracticeRun(wPtr, decks);
    end
    
    %Check for a supplied image directory
    if(~exist('imageDir', 'var'))
        error('No image directory specified!!!');
    end
    
    if( strcmpi(mORf, 'm') )
        myStim = GetStimuli(fullfile(imageDir, 'stim', 'Male'));
    else
        myStim = GetStimuli(fullfile(imageDir, 'stim', 'Female'));
    end
    
    Screen('Preference', 'VBLTimestampingMode', 1);
    global sIndex;
    sIndex = 1;
    
    %specify order for image stimuli (randomize the starting image)
    stimOrder = randperm(length(myStim)-1);
    stimOrder = stimOrder + 1;
    acc_reward = 0;
    acc_punish = 0;
    
    if(~exist('numTrials', 'var'))
        numTrials = 101;
    end
    
    trial= 1;
    gameOrder = zeros(5,numTrials); 
    respTimes = zeros(numTrials,6);
    respTimesGetSecs = zeros(numTrials);
    
    autoSelect = zeros(1, numTrials); %used to record any automatic deck selections (due to time)
    if( myPort ~= -1 )
        WaitForStart(wPtr);
        [deckParam, deckColors, deckTextures] = ShowDecks(wPtr, decks, imageDir, '', maxCards);
        stimBoxParam = ShowStimBox(wPtr, deckParam, imageDir);
        ShowRewardBar(wPtr, acc_reward, acc_punish, trial);
        
    elseif(exist('modelCommID', 'var') && ~isempty(modelCommID) && modelCommID ~= -1 )        
        %We will just update the display (in ACT-R w/out clearing it from
        %now on and thus we don't have to update in show decks everytime
        %just below the showdecks funtion in the trial loop below (this
        %follows w/ all the other display changes as well).
        %wait for model start message
        while( isempty(IGTMsg) || isempty(strfind(IGTMsg, 'model-run')) )
            IGTMsg = pnet(modelCommID, 'read', 'noblock');
        end

        IGTMsg = [];
        [deckParam, deckColors, deckTex] = ShowDecks(wPtr, decks, imageDir, modelCommID, maxCards);
        
        UpdateDisplayMsg(modelCommID, deckParam, deckColors, 'IGT', 'true');
        
        SyncMsg(modelCommID);
        mpMsgCount = 0;
        while( isempty(IGTMsg) || ~isempty(strfind(IGTMsg, 'set-mp-time')) )
            IGTMsg = pnet(modelCommID, 'read', 'noblock');
            
            if( ~isempty(strfind(IGTMsg, 'set-mp-time')) )
                disp(IGTMsg);
                SyncMsg(modelCommID);
                mpMsgCount = mpMsgCount + 1;
            end
            
            %Once we encounter two set-mp-time Msgs in a row, break from this
            %loop
            if( mpMsgCount > 1 )
                break;
            end
        end
        while( isempty(IGTMsg) )
            IGTMsg = pnet(modelCommID, 'read', 'noblock');
        end
        
        disp(IGTMsg);
        SyncMsg(modelCommID);
        msgTimer = timer;
        set(msgTimer, 'TimerFcn', {@CheckSocketMsgs, num2str(modelCommID)})
        set(msgTimer, 'StartDelay', 0);
        set(msgTimer, 'ExecutionMode', 'fixedDelay');
        set(msgTimer, 'Period', 0.002);
        
        modelMsg = [];
        
        start(msgTimer);
        stimBoxParam = ShowStimBox(wPtr, deckParam, imageDir, modelCommID, ...
            deckColors);
        if(~isempty(pnet(modelCommID, 'read', 'noblock', 'view')))
            pnet(modelCommID, 'read', 'noblock');
            SyncMsg(modelCommID);
        end
        ShowRewardBar(wPtr, acc_reward, acc_punish, trial);
        testMsg = pnet(modelCommID, 'read', 'noblock', 'view');
        if(~isempty(testMsg))
            pnet(modelCommID, 'read', 'noblock');
            SyncMsg(modelCommID);
        end
    end
        startTime = clock();
        startTimeT = GetSecs();
        fprintf(subjFile, 'Start: %d %d %d %d %d %.6f - %.6f\n', startTime(1), startTime(2), ...
        startTime(3), startTime(4), startTime(5), startTime(6), startTimeT); %Record Start time to subject file
    
    
    
    if( myPort ~= -1 && myPort )
        fprintf(serialFile, 'Start: %d %d %d %d %d %.6f - %.6f\n', startTime(1), startTime(2), ...
            startTime(3), startTime(4), startTime(5), startTime(6), startTimeT);
    end
    
    
    %%%Actual experiment (minus the initial practice) starts here
    while( trial < (numTrials + 1) ) % iteration of card selection by subject
        
        %Write to eye-tracker so we know this data should be associated
        %with a break (intertrial or 20-trial block)
        if(myPort ~= -1 && myPort)
            IOPort('Write', myPort, uint8(254));
        end
        
        startTimeT = GetSecs();
        
        %Every 20 trials we give the participant an opportunity for a break
        if( mod(trial, 20) == 0 && trial ~= 100 && myPort ~= -1 )
            TakeABreak(wPtr, serialFile, myPort, maxComponents, startTimeT);
        elseif( trial ~= 1 )
            InterTrialBreak(wPtr, tBPLength, stimBoxParam, serialFile, myPort, maxComponents, startTimeT);
        end
        
		ShowRewardBar(wPtr, acc_reward, acc_punish, trial);
        if( myPort ~= -1 )
            [deckParam, deckColors, deckTex] = ShowDecks(wPtr, decks, imageDir, '', maxCards);
        else
            [deckParam, deckColors, deckTex] = ShowDecks(wPtr, decks, imageDir, modelCommID, maxCards);
            
            if(~isempty(pnet(modelCommID, 'read', 'noblock', 'view')))
                pnet(modelCommID, 'read', 'noblock');
                SyncMsg(modelCommID);
            end
        end
        
        %Write trial number to IOPort (for data collection purposes)
        % & avoid potential conflict in data analysis with trial #68 (we sub
        % #68 for #250)
        if( myPort ~= -1 && myPort )
            if(trial == 68)
                    IOPort('Write', myPort, uint8(250));
            else
                    IOPort('Write', myPort, uint8(trial));
            end
        end
        if(myPort ~= -1)
            stimBoxParam = ShowStimBox(wPtr, deckParam, imageDir);
            [selectedDeck, respTime, autoSelect(trial)] = GetResp(decks, myPort);
        else
            if(~isempty(pnet(modelCommID, 'read', 'noblock', 'view')))
                pnet(modelCommID, 'read', 'noblock');
                SyncMsg(modelCommID);
            end
            stimBoxParam = ShowStimBox(wPtr, deckParam, imageDir, modelCommID, ...
                [cellstr(deckAColor) cellstr(deckBColor) cellstr(deckCColor) cellstr(deckDColor)]);
            if(~isempty(pnet(modelCommID, 'read', 'noblock', 'view')))
                pnet(modelCommID, 'read', 'noblock');
                SyncMsg(modelCommID);
            end
            [selectedDeck, respTime, autoSelect(trial)] = GetResp(decks, myPort, modelCommID);
            
            if(~isempty(pnet(modelCommID, 'read', 'noblock', 'view')))
                pnet(modelCommID, 'read', 'noblock');
                SyncMsg(modelCommID);
            end
        end
        disp(selectedDeck)
        current_reward = 0;
        current_punish = 0;
        isRed = 0;
        deckSize = size(decks.index, 2);

        if( strcmpi(selectedDeck, 'escape') )
            break;
        end
        
        if( strcmpi(selectedDeck, '\') && myPort ~= -1 )
            Calibrate(wPtr);
            continue;
        end
        
        %Test for selections from any other number of decks (up to 9)
        for i = 1:(deckSize)
            switch i
                case 1
                    keyGlyphTest = strcat(num2str(i), '!');
                case 2
                    keyGlyphTest = strcat(num2str(i), '@');
                case 3
                    keyGlyphTest = strcat(num2str(i), '#');
                case 4
                    keyGlyphTest = strcat(num2str(i), '$');
                case 5
                    keyGlyphTest = strcat(num2str(i), '%');
                case 6
                    keyGlyphTest = strcat(num2str(i), '^');
                case 7
                    keyGlyphTest = strcat(num2str(i), '&');
                case 8
                    keyGlyphTest = strcat(num2str(i), '*');
                case 9
                    keyGlyphTest = strcat(num2str(i), '(');
            end
            
            %update decks struct for card selected (& set selectedDeck
            % variable
            if( strcmpi(selectedDeck, char(i+96)) || ...
                 strcmpi(selectedDeck, keyGlyphTest) || ...
                 strcmpi(selectedDeck, num2str(i)) )
             
                if( decks.index(1,i) <= 40 )
                    current_reward = decks.reward(i,decks.index(1,i));
                    current_punish = decks.punish(i,decks.index(1,i));
                    isRed = decks.redCard(i,decks.index(1,i));
                    decks.index(1,i) = decks.index(1,i) + 1;
                    selectedDeck = num2str(i);
                else
                    continue;
                end
            end
        end
        respTimes(trial) = respTime;
        respTimesGetSecs(trial) = respTime;
        
        ShowMsg(wPtr, imageDir, current_reward, current_punish, selectedDeck, ...
            stimBoxParam, isRed, group, myStim, stimOrder(sIndex), ...
            myPort, modelCommID, [{deckParam} deckColors], mORf, dPLength, rlPLength, sPLength);
        acc_reward = acc_reward + current_reward;
        acc_punish = acc_punish + current_punish;
        gameOrder(:,trial) = [str2num(selectedDeck) current_reward acc_reward current_punish acc_punish];
        if( sIndex == 5 )
            sIndex = 1;
        else
            sIndex = sIndex+1;
        end
   
        trial=trial+ 1;
        ShowRewardBar(wPtr, acc_reward, acc_punish, trial);
        if(exist('modelCommID', 'var') && ~isempty(modelCommID) && modelCommID ~= -1 )
           UpdateDisplayMsg(modelCommID, deckParam, [cellstr(deckAColor) ...
                cellstr(deckBColor) cellstr(deckCColor) cellstr(deckDColor)], 'IGT', 'false', [], [], [], 1);
           disp('start next trial');
           %Wait for model's attention to shift to the message to start the new
           %trial
           SyncMsg(modelCommID);
           modelMsg = pnet(modelCommID, 'read', 'noblock');
           while(isempty(strfind(modelMsg, 'Next-Trial')))
              if(~isempty(modelMsg))
                  SyncMsg(modelCommID);
              end
              modelMsg = pnet(modelCommID, 'read', 'noblock');
           end
           SyncMsg(modelCommID);
           disp(trial);
        end
        for j = 1:size(deckTex, 2)
            disp(deckTex{j})
            Screen('Close', deckTex{j});
            disp('closed')

        end
    end
    
    if( myPort ~= -1 && myPort )
        %Signify the task has finished
        IOPort('Write', myPort, uint8(255));
    elseif(exist('modelCommID', 'var') && ~isempty(modelCommID) && modelCommID ~= -1 )
        SyncMsg(modelCommID);
        %Let the model know that the task is finished
        pnet(modelCommID, 'write', sprintf(char(strcat('{"model":"IGT",',...
                    '"method":"schedule-model-break","params":{"event":"(matlab-stop)"}}\n'))));
    end
    
    for i=1:(trial-1)
        fprintf(subjFile, '%d\t%.6f\t%.6f\t%d\t%d\t%d\t%d\t%d\n', i, respTimesGetSecs(i),respTimes(i), gameOrder(1,i), ...
                   gameOrder(2,i), gameOrder(3,i), gameOrder(4,i) , gameOrder(5,i));
    end
    
    fclose(subjFile);
    Finished(wPtr, myPort, modelCommID);
    if( myPort ~= -1 && myPort )
        GetEyeTrackerData(startTimeT, GetSecs(), myPort, serialFile, startTime, maxComponents);
    end
    Quit(myPort);
end
