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
import math
import random
from Array import *

class DeckMathModel(object):
    ''' Parent class to build a Model that simulates deck selection from a gambling task
     (that is, or is similar to, the IGT)
    '''
    #So we can use abstract methods
    __metaclass__  = abc.ABCMeta
    def __init__(self, id="GenericMathModel", c=0, a=0, update_fun=None, \
                choice_fun=None):
        ''' All of our models have an ID, a consistency param, and a learning rate param

        Arguments:
            c   --  consistency parameter
            a   --  learning/decay rate
            updateFun --  update function used to update the expectancy
            choice_fun -- function used to find parameter important for deck
                            choice probabilities
        '''
        self.id = id
        self.c = c
        self.a = a
        self._rand_state = numpy.random.RandomState()
        self.update_fun = update_fun
        if (self.update_fun is None):
            self.update_fun = DeckMathModel._delta_update_fun
        self.choice_fun = choice_fun
        if (self.choice_fun is None):
            self.choice_fun = DeckMathModel._trial_dep

    def select_deck(self, num_decks, n_cards_selected, max_cards, curr_trial, \
                    expectancy):
        '''chooses a deck based on current state and returns selection
            (also updates the current_trial)
        Ouput:
            python list w/ integer that represents the deck chosen by the model
             and current trial
        '''
        #We use a pseudorandom number as our token, to signify when we have
        # decks that should have a probability of 0 due to the maximum number of
        # cards being selected from that deck
        deck_prob_token = random.random()

        #Calculate Phi for probab
        phi = self.choice_fun(self.c, curr_trial)
        deck_probs = [0] * num_decks
        deck_select = -1

        for i in range(num_decks):
            if (n_cards_selected[i] < max_cards):
                deck_probs[i] = phi * expectancy[i]
            else:
                deck_probs[i] = deck_prob_token

        nzdp = [x for x in deck_probs if x != deck_prob_token]

        temp_deck_probs = deck_probs[:]

        for i in range(num_decks):
            if( deck_probs[i] != deck_prob_token ):
                deck_probs[i] = math.exp(deck_probs[i] - max(nzdp)) / \
                                math.fsum([math.exp(x - max(nzdp)) for x in nzdp])
            else:
                deck_probs[i] = 0

        while deck_select == -1 or n_cards_selected[deck_select] >= max_cards:
            deck_select = list(self._rand_state.multinomial(1, deck_probs))
            deck_select = deck_select.index(1)
        n_cards_selected[deck_select] += 1
        return (deck_select)

    def get_rand_state(self):
        return (self._rand_state)

    def set_model_seed(self, seed):
        self._rand_state.seed(seed)

    @abc.abstractmethod
    def get_util(self, rew, punish):
        '''Method to get utility based on the type of model (e.g., EV)

        Arguments:
            rew   --  reward
            punish -- punishment
        Output:
            integer that represents the new utility
        '''
        pass


    def update_expectancy(self, deck_s, deck_util, deck_exp):
        ''' Updates expectancy based on current internal state

        Arguments:
            deck_s  -- integer representing the deck selected
            deck_util   -- Utility for selected deck
            deck_exp    --  Expectancy array
        '''

        #We use the internal update expectancy function to do the actual math
        self.update_fun(deck_s, deck_util, deck_exp, self.a)

    # -- Utility (static) methods

    @staticmethod
    def _trial_dep(c,trial):
        ''' Function to calculate parameter for trial-dependent deck probability
                calculation
        Arguments:
            c   --  consistency parameter
            trial   --  current trial
        '''
        phi = 0
        #Can't raise 0 to any number but 0 (in which case, the result is 1)
        if (trial / 10.0 != 0):
            phi = (trial/10.0) ** c
        elif (c == 0):
            phi = 1
        return (phi)

    @staticmethod
    def _trial_indep(c,trial=0):
        ''' Function to calculate parameter for trial-independent deck
                probability calculation
        Arguments:
            c   --  consistency parameter
            trial   --  current trial (not used here, but kept for consistency)
        '''
        return (3 ** (c - 1.0))

    @staticmethod
    def _delta_update_fun(deck_s, util, expectancy, alpha):
        ''' Function to update expectancy according to delta function

        Arguments:
            deck_s -- integer representing the deck selected
            util -- Utility for selected deck
            expectancy  --  Python list that represents the current expectancies
                                for each deck
            alpha -- learning rate parameter
        '''
        expectancy[deck_s] += alpha * (util - expectancy[deck_s])

    @staticmethod
    def _decay_update_fun(deck_s, util, expectancy, alpha):
        ''' Function to update expectancy according to delta function

        Arguments:
            deck_s -- integer representing the deck selected
            util -- Utility for selected deck
            expectancy  --  Python list that represents the current expectancies
                                for each deck
            alpha -- decay rate parameter
        '''
        #Apply decay to all values in x
        expectancy[:] = [x*alpha for x in expectancy]
        #Add utility to deck selected
        expectancy[deck_s] += util

class EVMathModel(DeckMathModel):
    ''' Implements expectancy valence model
    '''

    def __init__(self, id="GenericEVModel", c=0.32, a=0.34, update_fun=None, \
                choice_fun=None, weight=0.35):
                super(EVMathModel, self).__init__(id,c,a,update_fun,choice_fun)
                self.weight = weight

    def get_util(self, rew, punish):
        '''Method to get utility based on the type of model (e.g., EV)

        Arguments:
            rew   --  reward
            punish -- punishment
        Output:
            integer that represents the new utility
        '''
        return (((1 - self.weight) * rew) - (self.weight * punish))

class PVMathModel(DeckMathModel):
    ''' Implements prospective valence model
    '''

    def __init__(self, id="GenericEVModel", c=0, a=0, update_fun=None, \
                choice_fun=None, alpha=0, l=0):
                super(PVMathModel, self).__init__(id,c,a,update_fun,choice_fun)
                self.alpha = alpha
                self.l = l

    def get_util(self, rew, punish):
        '''Method to get utility based on the type of model (e.g., EV)

        Arguments:
            rew   --  reward
            punish -- punishment
        Output:
            integer that represents the new utility
        '''
        net_gain = rew - punish
        if (net_gain >= 0):
            return (math.pow(net_gain, self.alpha))
        else:
            return (self.l * math.pow(abs(net_gain), self.alpha))


class Decks(object):
    '''Creates objects that provide deck information for simulation of model
    '''
    def __init__(self, num_decks=4, deck_size=40, set_reward_fun=None, \
                set_punish_fun=None):
        self.reward = Array2D(num_decks, deck_size, True)
        self.punish = Array2D(num_decks, deck_size, True)
        self.num_decks = num_decks
        self.deck_size = deck_size
        self.set_reward_fun = set_reward_fun
        self.set_punish_fun = set_punish_fun
        if (self.set_reward_fun is None):
            self.set_reward_fun = Decks._Becharaetal_2000_rew
        if (self.set_punish_fun is None):
            self.set_punish_fun = Decks._Becharaetal_2000_pun
        self.set_reward_fun(self.reward)
        self.set_punish_fun(self.punish)

    def get_num_decks(self):
        return (self.num_decks)

    def get_deck_size(self):
        return (self.deck_size)

    def get_reward(self):
        return (self.reward)

    def get_punish(self):
        return (self.get_punish)

    @staticmethod
    def _Becharaetal_2000_rew(decks):
        ''' sets the deck to the reward distribution from Bechara et al (2000)

        Arguments
            decks   --  2D array that represents the distribution of rewards for
                        decks
        '''
        for j in range(decks.num_cols()):
            decks[0,j] = 100
            decks[1,j] = 100
            decks[2,j] = 50
            decks[3,j] = 50


    @staticmethod
    def _Becharaetal_2000_pun(decks):
        ''' sets the deck to the punishment distribution from Bechara et al (2000)

        Arguments
            decks   --  2D array that represents the distribution of punishments
                        for decks
        '''
        decks[0,2] = 150
        decks[0,4] = 300
        decks[0,6] = 200
        decks[0,8] = 250
        decks[0,9] = 350
        decks[0,11] = 350
        decks[0,13] = 250
        decks[0,14] = 200
        decks[0,16] = 300
        decks[0,17] = 150
        decks[0,21] = 300
        decks[0,23] = 350
        decks[0,25] = 200
        decks[0,26] = 250
        decks[0,27] = 150
        decks[0,30] = 350
        decks[0,31] = 200
        decks[0,32] = 250
        decks[0,36] = 150
        decks[0,37] = 300

        decks[1,8] = 1250
        decks[1,13] = 1250
        decks[1,20] = 1250
        decks[1,31] = 1250

        decks[2,2] = 50
        decks[2,4] = 50;
        decks[2,6] = 50;
        decks[2,8] = 50;
        decks[2,9] = 50;
        decks[2,11] = 25;
        decks[2,12] = 75;
        decks[2,16] = 25;
        decks[2,17] = 75;
        decks[2,19] = 50;
        decks[2,23] = 50;
        decks[2,24] = 25;
        decks[2,25] = 50;
        decks[2,28] = 75;
        decks[2,29] = 50;
        decks[2,33] = 25;
        decks[2,34] = 25;
        decks[2,36] = 75;
        decks[2,38] = 50;
        decks[2,39] = 75;

        decks[3,9] = 250;
        decks[3,19] = 250;
        decks[3,28] = 250;
        decks[3,34] = 250;


