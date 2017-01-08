'''
By Christopher L. Dancy,
    christopher.dancy@bucknell.edu,
    Assistant Professor @ Bucknell University

Class to simulate Math Model w/ a given penalty distribution &
Function to run Model in MindModeling simulation
'''

from DeckMathModel import *

class IGTSim(object):
    ''' class used to run a IGT Simulation w/ a DeckMathModel type object
    '''

    #Number of trials in each block
    BLOCK_SIZE = 20

    def __init__(self, decks, math_model):
        '''
        Arguments:
            decks -- object that contains reward and punishment
            math_model -- The Math Model object (should be an instance of a
             math_model)
        '''
        self.decks = decks
        self.math_model = math_model

    def run_sim(self, num_trials, num_runs):
        ''' runs a simulation w/ numTrials, numRuns times
        Arguments:
            num_trials -- Total number of trials per run
                         (a trial is one card selected from a deck)
            num_runs -- Total number of runs per simulation

        Output:
            Dictionary of deck selection proportions for each block
             each key is in the form "b(BLOCKNUMBER)-(DECKNUMBER)"
             s.t., BLOCKNUMBER contained in {0,...,num_trials//BLOCK_SIZE} &
             s.t., DECKNUMBER conatined in {0,...,decks.get_num_decks()}
             for example - b0-0 is block 0, deck 0
        '''
        #Dictionary that holds deck selection proportions for each block
        deck_prop_save = {}
        num_blocks = num_trials//IGTSim.BLOCK_SIZE
        for i in range(num_blocks):
            for j in range(self.decks.get_num_decks()):
                deck_prop_save["b"+str(i)+"-"+str(j)] = 0
                deck_prop_save["b"+str(i)+"-"+str(j)] = 0
                deck_prop_save["b"+str(i)+"-"+str(j)] = 0
                deck_prop_save["b"+str(i)+"-"+str(j)] = 0

        #deck_prop_save = Array2D((num_trials//IGTSim.BLOCK_SIZE), self.decks.get_num_decks(), True)
        for i in range(num_runs):
            total_score = 0;
            deck_exp = [1] * self.decks.get_num_decks()
            n_cards_selected = [0] * self.decks.get_num_decks()

            for j in range(num_trials):
                deck_s = self.math_model.select_deck(self.decks.get_num_decks(), \
                                            n_cards_selected, \
                                            self.decks.get_deck_size(), \
                                            j, deck_exp)

                rew = self.decks.reward[deck_s,(n_cards_selected[deck_s]-1)]
                punish = self.decks.punish[deck_s,(n_cards_selected[deck_s]-1)]

                util = self.math_model.get_util(rew, punish)
                self.math_model.update_expectancy(deck_s, util, deck_exp)
                deck_prop_save["b"+str(j//IGTSim.BLOCK_SIZE)+"-"+str(deck_s)] += 1

        for key in deck_prop_save.keys():
                deck_prop_save[key] = deck_prop_save[key] / float((num_runs * IGTSim.BLOCK_SIZE))

        return (deck_prop_save)




# run
# This function takes two inputs and returns the result of several mathematical operations.
#
# IMPORTANT: The formal arguments here must match the IV names specified during job submission exactly,
# but order does not matter.
def run_ev(update_choice, c, a, weight):
    '''Function to run in MindModeling environment

    Arguments:
        'updateChoice' - should be numbers to represent different
            possible combinations of model choices:
            ((DELta Update equation OR DECay Update equation) AND
            (trial-dependent choice rule OR trial-independent choice rule)
        c - 'Sensitivity' parameter (the higher, the more deterministic)
        a - updating or recency parameter (this is currently alpha in the
             actual mathModel file)
        weight - 'Attention to loss' parameter
    Output:
        Dictionary of deck selection proportions for each block
         each key is in the form "b(BLOCKNUMBER)-(DECKNUMBER)"
         s.t., BLOCKNUMBER contained in {0,...,num_trials//BLOCK_SIZE} &
         s.t., DECKNUMBER conatined in {0,...,decks.get_num_decks()}
         for example - b0-0 is block 0, deck 0
    '''

    #Convert IVs to required types
    update_choice = int(update_choice)
    c = float(c)
    a = float(a)
    weight = float(weight)

    if (update_choice == 0):
        update_fun = DeckMathModel._delta_update_fun
        choice_fun = DeckMathModel._trial_dep
    elif (update_choice == 1):
        update_fun = DeckMathModel._delta_update_fun
        choice_fun = DeckMathModel._trial_indep
    elif (update_choice == 2):
        update_fun = DeckMathModel._decay_update_fun
        choice_fun = DeckMathModel._trial_dep
    else:
        update_fun = DeckMathModel._decay_update_fun
        choice_fun = DeckMathModel._trial_indep


    my_sim = IGTSim(Decks(), EVMathModel("MindModelingRun", c, a, update_fun, \
                                        choice_fun, weight))

    dvs = my_sim.run_sim(100, 1000)
    fixed_dvs = {}

    # Convert our DVs to what MindModeling expects
    for key in dvs.keys():
        if (str.find(key, "-0") != -1):
            fixed_dvs[str.replace(key, "-0", "a")] = dvs[key]
        elif (str.find(key, "-1") != -1):
            fixed_dvs[str.replace(key, "-1", "b")] = dvs[key]
        elif (str.find(key, "-2") != -1):
            fixed_dvs[str.replace(key, "-2", "c")] = dvs[key]
        elif (str.find(key, "-3") != -1):
            fixed_dvs[str.replace(key, "-3", "d")] = dvs[key]

    # Now simply return the associative array. This will be collected by MindModeling and aggreagated into
    # a single text file, where each line in the file is a tab-delimited set of columns containing:
    # IVs, DVs, target information (if using an optimiation technique), and runtime info
    return fixed_dvs

def frange(start, stop, step):
    i = start
    while i < stop:
        yield i
        i += step

run_ev(0,0,0,0)