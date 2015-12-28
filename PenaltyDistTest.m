function [maxCards decks] = PenaltyDistTest()

decks.reward = zeros(4,10000);
decks.punish = zeros(4,10000);
decks.redCard = zeros(4,10000);
maxCards = 10000;
decks.index = ones(1,4);
decks.names = ['A', 'B', 'C', 'D'];

decks.reward(:,:) = 100;

decks.punish(:,:) = 50;

end