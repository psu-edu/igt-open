function Instructions(wPtr)
	insText = '';
	insFile = fopen('instructions.txt');
	tempLine = fgets(insFile);
	lNum = 0;
	while( tempLine ~= -1 )
		insText = [insText tempLine];
		tempLine = fgets(insFile);
	end
	Screen('TextStyle', wPtr, 0);
	DrawFormattedText(wPtr, insText, 100, 100, 0, 200); 
	Screen('Flip', wPtr);
	WaitSecs(5);
	KbQueueCreate();
    KbQueueStart();
	KbQueueFlush();
	while(1)
		[ keyIsDown fP fR lP lR ] = KbQueueCheck();
        
        if( isempty(KbName(fP)) || length(find(fP)) ~= 1)
            continue;
        end
      
        if( keyIsDown && strcmpi(KbName(fP), 'space') )
			break;
		else
			continue;
		end
	end
	KbQueueStop();
	KbQueueFlush();
	Screen('TextSize', wPtr, 24);
end