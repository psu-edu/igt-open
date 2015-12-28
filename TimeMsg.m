%%
%JSON Function Message
%%markDeck = {deck-screen-x, 'deck-color'}
%%stimBox = {[stimBoxParam], 'stimBoxValue'}
%%rewLoss = {[rewParam], [rewVal], [lossParam], [lossVal]}
function TimeMsg(modelCommID)
    pnet(modelCommID, 'write', sprintf(char(strcat('{"model":"IGT",',...
                    '"method":"trigger-event","params":{"event":"(send-mp-time (get-module json-interface))"}}\n'))));
end