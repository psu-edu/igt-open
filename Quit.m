function Quit(myPort)
    pause(0.1);
    Screen('CloseAll');
    if( myPort == -1 )
        pnet('closeall');
        quit;
    end
end