function WaitForStart(wPtr)
    while KbCheck; end
    white = WhiteIndex(wPtr);
    black = BlackIndex(wPtr);
    gray = (white + black) / 2;
    screenSize = Screen('Resolution', wPtr);
    offsetW = 200;
    textH = screenSize.height / 2;
    textW = screenSize.width / 2;
    Screen('FillRect', wPtr, white);
    Screen('TextFont', wPtr, char('Helvetica'));
    Screen('TextStyle', wPtr, 1);
    Screen('TextSize', wPtr, 26);
    Screen('DrawText', wPtr, 'Now that you have practiced, press any key to begin', textW - offsetW, textH , black, gray);
    Screen(wPtr, 'Flip');
    %(Need to change this to 3 when testing on my (CLD) normal laptop)
    KbWait(3);
end

