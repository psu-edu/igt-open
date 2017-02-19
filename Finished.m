function Finished(wPtr, myPort, modelCommID)
    if( myPort ~= -1 )
        while KbCheck; end
        white = WhiteIndex(wPtr); % pixel value for white
        black = BlackIndex(wPtr); % pixel value for black
        gray = (white + black) / 2;
        screenSize = Screen('Resolution', wPtr);
        wSpace = screenSize.width / 2;
        hSpace = screenSize.height / 3;
        offset = 40;
        offsetW = 400;
        textH = hSpace * 1.5;
        textW = wSpace;
        Screen('TextFont', wPtr, char('Helvetica'));
        Screen('TextStyle', wPtr, 1);
        Screen('TextSize', wPtr, 30);
        Screen('DrawText', wPtr, 'Game has been Finished! Please notify experimenter.', textW - offsetW, textH + 80, black, gray);
        rect = [(screenSize.width / 2) (screenSize.height / 2) (screenSize.width / 2 + 20) (screenSize.height / 2 + 20)];
        Screen(wPtr, 'Flip');
        %(Need to change this to 3 when testing on my (CLD) normal laptop)
        KbWait(3);
        Screen(wPtr, 'Flip');        
    end
end