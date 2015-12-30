function [selectedDeck, respTimeGetSecs, respTime, randomSelect] = GetResp(decks, myPort, modelCommID)
    %disp('In GetResp');
    selectedDeck = [];
    randomSelect = 0;
    respTimeGetSecs = [];
    respTime = [];
    startTime = [];
    tempDeck = [];
    startRespTime = GetSecs();
    tic;
    
    if( myPort ~= -1 )
        KbQueueCreate();
        KbQueueStart();
    end
    if( myPort == -1 )

        TimeMsg(modelCommID);
        while( isempty(selectedDeck) )
            modelMsg = pnet(modelCommID, 'read', 'noblock');

            if( ~isempty(strfind(modelMsg, '"keypress",')) )
                keyCodeLoc = strfind(modelMsg, '"keycode":') + 10;
                endKeyCodeLoc = strfind(modelMsg(keyCodeLoc:end), '}');
                tempDeck = modelMsg(keyCodeLoc:keyCodeLoc+endKeyCodeLoc(1)-2);
                tempDeck = str2double(tempDeck);
                tempDeck = char(tempDeck);

                if( length(modelMsg) <= 1 )
                    modelMsg = pnet(modelCommID, 'read', 'noblock');
                end

                %If we didn't have a set-mp-time (ACT-R time) message
                %waiting to be digested, we request the time from ACT-R
                if( isempty(strfind(modelMsg, 'set-mp-time')))
                    TimeMsg(modelCommID);
                    while(isempty(strfind(modelMsg, 'set-mp-time')))
                       modelMsg = pnet(modelCommID, 'read', 'noblock');
                    end
                end

                SyncMsg(modelCommID);
                currTime = ConvertJSONTime(modelMsg);
                respTime = currTime-startTime;
            elseif( ~isempty(modelMsg) )
                if( ~isempty(strfind(modelMsg, '"set-mp-time"')) )
                    if( isempty(startTime) )
                        startTime = ConvertJSONTime(modelMsg);
                    else
                        currTime = ConvertJSONTime(modelMsg);
                        respTime = currTime-startTime;
                    end
                    SyncMsg(modelCommID);
                    if( respTime < 3.5 )
                        TimeMsg(modelCommID);
                    end
                else
                    SyncMsg(modelCommID);
                    continue;
                end
            else
                continue;
            end

            if( strcmpi(tempDeck, '1') )
                if( decks.index(1,1) > 40 )
                    continue;
                else
                    selectedDeck = tempDeck;
                end
            elseif( strcmpi(tempDeck, '2') )
                if( decks.index(1,2) > 40 )
                    continue;
                else
                    selectedDeck = tempDeck;
                end
            elseif( strcmpi(tempDeck, '3') )
                if( decks.index(1,3) > 40 )
                    continue;
                else
                    selectedDeck = tempDeck;
                end
            elseif( strcmpi(tempDeck, '4') )
                if( decks.index(1,4) > 40 )
                    continue;
                else
                    selectedDeck = tempDeck;
                end
            end
        end
    else
        while( (GetSecs() - startRespTime) < 3.5 )
            [ keyIsDown fP fR lP lR ] = KbQueueCheck();
            respTime = toc;
            respTimeGetSecs = GetSecs();


            if( isempty(KbName(fP)) || length(find(fP)) ~= 1)
                continue;
            end
            
            if( keyIsDown )
                %First we test the case of being at or above our normal
                % number of decks (for the IGT)
                if( size(decks.index, 2) >= 4 )
                    if( strcmpi(KbName(fP), 'a') || strcmpi(KbName(fP),'1!') || strcmpi(KbName(fP), '1')  )
                        if( decks.index(1,1) > 40 )
                            continue;
                        else
                            selectedDeck = KbName(fP);
                            break;
                        end
                    elseif( strcmpi(KbName(fP), 'b') || strcmpi(KbName(fP), '2@') || strcmpi(KbName(fP), '2') )
                        if( decks.index(1,2) > 40 )
                            continue;
                        else
                            selectedDeck = KbName(fP);
                            break;
                        end
                    elseif( strcmpi(KbName(fP), 'c') || strcmpi(KbName(fP), '3#') || strcmpi(KbName(fP), '3') )
                        if( decks.index(1,3) > 40 )
                            continue;
                        else
                            selectedDeck = KbName(fP);
                            break;
                        end
                    elseif( strcmpi(KbName(fP), 'd') || strcmpi(KbName(fP), '4$') || strcmpi(KbName(fP), '4') )
                        if( decks.index(1,4) > 40 )
                            continue;
                        else
                            selectedDeck = KbName(fP);
                            break;
                        end
                    elseif( strcmpi(KbName(fP), 'escape') )
                        selectedDeck = KbName(fP);
                        break;
                    end
                    
                    %Get key values for any other number of decks (up to 9)
                    for i = 1:(size(decks.index, 2) - 4)
                        keyTest = i + 4;
                        switch i
                            case 1
                                keyGlyphTest = strcat(num2str(keyTest), '%');
                            case 2
                                keyGlyphTest = strcat(num2str(keyTest), '^');
                            case 3
                                keyGlyphTest = strcat(num2str(keyTest), '&');
                            case 4
                                keyGlyphTest = strcat(num2str(keyTest), '*');
                            case 5
                                keyGlyphTest = strcat(num2str(keyTest), '(');
                        end
                        if( strcmpi(KbName(fP), keyGlyphTest) || strcmpi(KbName(fP), num2str(keyTest)) )
                            if( decks.index(1,keyTest) > 40 )
                                continue
                            else
                                selectedDeck = KbName(fP);
                                break;
                            end
                        end
                    end
                end    
            end
        end
    end
    if( myPort ~= -1 )
        KbQueueStop();
        KbQueueFlush();
    end
    
    if( isempty(selectedDeck) )
        rNum = randperm(size(decks.index, 2));
        selectedDeck = num2str(rNum(1));
        rNumCount = 2;
        while( decks.index(1, str2double(selectedDeck)) >= 40 )
            selectedDeck = num2str(rNum(rNumCount));
            if( myPort == -1 )
                %pnet(modelCommID, 'write', sprintf(char('Matlab-Skipped\n')));
            end
            rNumCount = rNumCount + 1;
        end
        randomSelect = 1;
    end
end