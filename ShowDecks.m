function [deckLocSize, deckColors] = ShowDecks(wPtr, decks, imageDir, modelCommID, maxCards)
    %disp('In ShowDecks');
    screenSize = Screen('Resolution', wPtr);
    
    if( ~exist('maxCards','var') || isempty(maxCards) )
        maxCards = 40;
    end
    
    if( exist('modelCommID', 'var') && ~isempty(modelCommID) && modelCommID ~= -1)
        wSpace = (1680 / 1.8); % width space
        hSpace = 1050;
    else
        wSpace = (screenSize.width / 1.8);
        hSpace = screenSize.height;
    end
    posX = (wSpace / 5);
    posY = ((hSpace / 2) - 245);
    cardWidth = 200;
    cardHeight = 278;
    
    deckLocSize = [posX posY cardWidth cardHeight];

    % deck with labels
    imgA = imread(fullfile(imageDir, 'a.jpeg'), 'JPG');
    imgB = imread(fullfile(imageDir, 'b.jpeg'), 'JPG');
    imgC = imread(fullfile(imageDir, 'c.jpeg'), 'JPG');
    imgD = imread(fullfile(imageDir, 'd.jpeg'), 'JPG');
    
    imgs = cell(size(decks.index, 2));
    deckColors = cell(size(decks.index, 2));
    textures = cell(size(decks.index, 2));
    deckParam = [posX, posY, posX + cardWidth, posY + cardHeight];
    
    for i = 1:size(decks.index, 2)
        imgs{i} = imread(fullfile(imageDir, strcat(i, '.jpeg')), 'JPG');
        if( decks.index(1,i) > maxCards )
            imgs{i} = imread(fullfile(imageDir, 'exhaustedDeck.jpeg'), 'JPG');
            deckColors{i} = 'white';
        else
            deckColors{i} = 'blue';
        end
        textures{i} = Screen('MakeTexture', wPtr, double(img{i}));
        Screen('DrawTextures', wPtr, textures{i}, [], deckParam');
        deckParam = deckParam + [posX + cardWidth, 0, posX + cardWidth, 0];
    end
%     if (decks.index(1,1) > maxCards)
%         imgA = imread(fullfile(imageDir, 'exhaustedDeck.jpeg'), 'JPG');
%         deckAColor = 'white';
%     else
%         deckAColor = 'blue';
%     end
%     if (decks.index(1,2) > maxCards)
%         imgB = imread(fullfile(imageDir, 'exhaustedDeck.jpeg'), 'JPG');
%         deckBColor = 'white';
%     else
%         deckBColor = 'blue';
%     end
%     if (decks.index(1,3) > maxCards)
%         imgC = imread(fullfile(imageDir, 'exhaustedDeck.jpeg'), 'JPG');
%         deckCColor = 'white';
%     else
%        deckCColor = 'blue';
%     end
%     if (decks.index(1,4) > maxCards)
%         imgD = imread(fullfile(imageDir, 'exhaustedDeck.jpeg'), 'JPG');
%         deckDColor = 'white';
%     else
%         deckDColor = 'blue';
%     end

%     textureA = Screen('MakeTexture', wPtr, double(imgA));
%     textureB = Screen('MakeTexture', wPtr, double(imgB));
%     textureC = Screen('MakeTexture', wPtr, double(imgC));
%     textureD = Screen('MakeTexture', wPtr, double(imgD));
% 
%     deckA = [posX, posY, posX + cardWidth, posY + cardHeight];
%     deckB = deckA + [posX + cardWidth, 0, posX + cardWidth, 0];
%     deckC = deckB + [posX + cardWidth, 0, posX + cardWidth, 0];
%     deckD = deckC + [posX + cardWidth, 0, posX + cardWidth, 0];
%     
%     Screen('DrawTextures', wPtr, textureA, [], deckA');
%     Screen('DrawTextures', wPtr, textureB, [], deckB');
%     Screen('DrawTextures', wPtr, textureC, [], deckC');
%     Screen('DrawTextures', wPtr, textureD, [], deckD');
    
%     decks = [deckA, deckB, deckC, deckD, textureA, textureB, textureC, textureD];
end