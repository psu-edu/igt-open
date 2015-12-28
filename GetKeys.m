function [myKeys] = GetKeys()
    myKeys = zeros(256,1);
    myKeys(KbName('ESCAPE')) = 1;
    myKeys(KbName('middle_mouse')) = 1;
    myKeys(KbName('a')) = 1;
    myKeys(KbName('A')) = 1;
    myKeys(KbName('b')) = 1;
    myKeys(KbName('B')) = 1;
    myKeys(KbName('c')) = 1;
    myKeys(KbName('C')) = 1;
    myKeys(KbName('d')) = 1;
    myKeys(KbName('D')) = 1;
    myKeys(KbName('1')) = 1;
    myKeys(KbName('2')) = 1;
    myKeys(KbName('3')) = 1;
    myKeys(KbName('4')) = 1;
end