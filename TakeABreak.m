function TakeABreak(wPtr, serialFile, myPort, maxComponents, eyeStartTime)
    WaitSecs(1);
    screenSize = Screen('Resolution', wPtr);
    Screen('FillRect', wPtr, WhiteIndex(wPtr));
    Screen('TextFont', wPtr, char('Helvetica'));
    Screen('TextStyle', wPtr, 1);
    Screen('TextSize', wPtr, 26);
    Screen('DrawText', wPtr, 'Time to take a break! Please notify your experimenter.', ...
        screenSize.width/4, screenSize.height/2, [0 0 0]);

    WaitSecs(0.5);
    Screen(wPtr, 'Flip');
    %(Need to change this to 3 when testing on my (CLD) normal laptop)
	KbQueueCreate();
    KbQueueStart();
	KbQueueFlush();
    while( 1 )
		[ isDown fP fR lP lR ] = KbQueueCheck();
        %disp(isDown)
        if( (isempty(KbName(fP)) || length(find(fP)) ~= 1) && myPort ~= -1 && myPort)
			InterTrialDataCollect(serialFile, myPort, maxComponents, eyeStartTime);
            continue;
        elseif( isDown && strcmpi(KbName(fP), 'space') ), break;
        end 
    end
	KbQueueStop(3);
	KbQueueFlush(3);    
end

