'''
By Christopher L. Dancy,
    christopher.dancy@bucknell.edu,
    Assistant Professor @ Bucknell University

Class to create a model that simulates deck selection in a version of the
 Iowa Gambling Task (IGT)

A utility function (Decks) is also included here that can be
 changed/extended by anyone wishing to use a version of the IGT w/ a different
 distribution (or a different )
'''

import abc
import numpy
from Array import *

class DeckMathModel:
    ''' Parent class to build a Model that simulates deck selection from a gambling task
     (that is, or is similar to, the IGT)
    '''
    #So we can use abstract methods
    __metaclass__  = abc.ABCMeta
    def __init__(self, id="GenericMathModel", c=0, a=0, \
                 updateFun=self.DeckMathModel()._deltaUpdateFun, choiceFun=DeckMathModel()._trialDep):
        ''' All of our models have an ID, a consistency param, and a learning rate param

        Arguments:
            c   --  consistency parameter
            a   --  learning/decay rate
            updateFun --  update function used to update the expectancy
            choiceFun -- function used to find parameter important for deck
                            choice probabilities
        '''
        self.id = id
        self.c = c
        self.a = a
        self.updateFun = updateFun
        self.choiceFun = choiceFun
        self.currentTrial = 1
        self.expectancy = [] #Used to record the expancy for a given deck

    @abc.abstractmethod
    def selectDeck(self):
        ''' Method to select the deck given the internal attributes of the object
        '''
        pass

    def updateExpectancy(self, deckS, deckUtil):
        ''' Updates expectancy based on current internal state

        Arguments:
            deckS -- integer representing the deck selected
            deckUtil -- Utility for selected deck
        '''

        #We use the internal update expectancy function to do the actual math
        self.updateFun(deckS, deckUtil, self.expectancy, self.a)

    # -- Utility (static) methods

    @staticmethod
    def _trialDep(c,trial):
        ''' Function to calculate parameter for trial-dependent deck probability
                calculation
        Arguments:
            c   --  consistency parameter
            trial   --  current trial
        '''
        return ((trial/10) ** c)

    @staticmethod
    def _trialIndep(c,trial=0):
        ''' Function to calculate parameter for trial-independent deck
                probability calculation
        Arguments:
            c   --  consistency parameter
            trial   --  current trial (not used here, but kept for consistency)
        '''
        return (3 ** (c - 1))

    @staticmethod
    def _deltaUpdateFun(deckS, util, expectancy, alpha):
        ''' Function to update expectancy according to delta function

        Arguments:
            deckS -- integer representing the deck selected
            util -- Utility for selected deck
            expectancy  --  Python list that represents the current expectancies
                                for each deck
            alpha -- learning rate parameter
        '''
        expectancy[deckS] += alpha * (util - expectancy[deckS])

    @staticmethod
    def _decayUpdateFun(deckS, util, expectancy, alpha):
        ''' Function to update expectancy according to delta function

        Arguments:
            deckS -- integer representing the deck selected
            util -- Utility for selected deck
            expectancy  --  Python list that represents the current expectancies
                                for each deck
            alpha -- decay rate parameter
        '''
        #Apply decay to all values in x
        expectancy[:] = [x*alpha for x in expectancy]
        #Add utility to deck selected
        expectancy[deckS] += util

class Decks:
    '''Creates objects that provide deck information for simulation of model
    '''
    def __init__(self, num_decks=4, deck_size=40, /
                set_reward_fun=Decks()._BecharaEtAl_Rew_2000, /
                set_punish_fun=Decks()._BecharaEtAl_Pun_2000):
        self.reward = Array2D(num_decks, deck_size)
        self.punish = Array2D(num_decks, deck_size)
        self.set_reward_fun(self.decks)
        self.set_punish_fun(self.decks)

    @staticmethod
    def _BecharaEtAl_Rew_2000(decks):
        ''' sets the deck to the reward distribution from Bechara et al (2000)

        Arguments
            decks   --  2D array that represents the distribution of rewards for
                        decks
        '''
        for j in range(num_cols):
            decks[0,j] = 100
            decks[1,j] = 100
            decks[2,j] = 50
            decks[3,j] = 50


    @staticmethod
    def _BecharaEtAl_Pun_2000(decks):
        ''' sets the deck to the punishment distribution from Bechara et al (2000)

        Arguments
            decks   --  2D array that represents the distribution of punishments
                        for decks
        '''
        decks[1,3] = 150;
        decks[1,5] = 300;
        decks[1,7] = 200;
        decks[1,9] = 250;
        decks[1,10]= 350;
        decks[1,12]= 350;
        decks[1,14]= 250;
        decks[1,15]= 200;
        decks[1,17]= 300;
        decks[1,18]= 150;
        decks[1,22]= 300;
        decks[1,24]= 350;
        decks[1,26]= 200;
        decks[1,27]= 250;
        decks[1,28]= 150;
        decks[1,31]= 350;
        decks[1,32]= 200;
        decks[1,33]= 250;
        decks[1,37]= 150;
        decks[1,38]= 300;

        decks[2,9] = 1250;
        decks[2,14]= 1250;
        decks[2,21]= 1250;
        decks[2,32]= 1250;

        decks[3,3] = 50;
        decks[3,5] = 50;
        decks[3,7] = 50;
        decks[3,9] = 50;
        decks[3,10]= 50;
        decks[3,12]= 25;
        decks[3,13]= 75;
        decks[3,17]= 25;
        decks[3,18]= 75;
        decks[3,20]= 50;
        decks[3,24]= 50;
        decks[3,25]= 25;
        decks[3,26]= 50;
        decks[3,29]= 75;
        decks[3,30]= 50;
        decks[3,34]= 25;
        decks[3,35]= 25;
        decks[3,37]= 75;
        decks[3,39]= 50;
        decks[3,40]= 75;

        decks[4,10]= 250;
        decks[4,20]= 250;
        decks[4,29]= 250;
        decks[4,35]= 250;


