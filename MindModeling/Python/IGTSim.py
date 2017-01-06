'''
By Christopher L. Dancy,
    christopher.dancy@bucknell.edu,
    Assistant Professor @ Bucknell University

Class to simulate Math Model w/ a given penalty distribution &
Function to run Model in MindModeling simulation
'''

from DeckMathModel import *

class IGTSim:
    ''' class used to run a IGT Simulation w/ a DeckMathModel type object
    '''

    def __init__(self, decks, math_model):
        '''
        Arguments:
            decks -- object that contains reward and punishment
            math_model -- The Math Model object (should be an instance of a
             math_model)
        '''
        self.decks = decks
        self.math_model = math_model

    def runSim(self, num_trials, num_runs):
        ''' runs a simulation w/ numTrials, numRuns times
        Arguments:
            num_trials -- Total number of trials per run
                         (a trial is one card selected from a deck)
            num_runs -- Total number of runs per simulation
        '''

        for i in range(num_runs):
            total_score = 0;
            deckPropSave = []




# run
# This function takes two inputs and returns the result of several mathematical operations.
#
# IMPORTANT: The formal arguments here must match the IV names specified during job submission exactly,
# but order does not matter.
def run(IV1, IV2):

    # Data must be returned in an dictionary
    DVs = {}

    # Initialize the dependent variables
    # The keys must match the DV names specified during job submission exactly, but order does not matter.
    # Absence of any DVs will result in a failure, so you may want to initialize the values.
    # Here I initialize the value of each DV to -10000, because for this model it's a clear indicator
    # that the DV has not been calculated yet
    DVs['sum'] = -10000
    DVs['sqrt'] = -10000
    DVs['div'] = -10000

    # Convert formal parameters to correct datatype
    IV1=float(IV1)
    IV2=float(IV2)

    # Compute the mathmematical operations.  Here we immediately store them in the dictionary.
    DVs['sum'] = IV1 + IV2
    DVs['sqrt'] = scipy.sqrt(IV1+IV2)
    DVs['div'] = IV1/IV2

    # Now simply return the associative array. This will be collected by MindModeling and aggreagated into
    # a single text file, where each line in the file is a tab-delimited set of columns containing:
    # IVs, DVs, target information (if using an optimiation technique), and runtime info
    return DVs