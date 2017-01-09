function mmEVModelTest( input_args )
%MMEVMODELTEST: Small function to test parameter space (albeit on limited
%runs)
% by Christopher L. Dancy, christopher.dancy@bucknell.edu, Bucknell
%  University

 % Loop for updateChoice
 for i = 1:4
     for j = -10:0.5:10
         for k = 0:0.05:1
             for l = 0:0.05:1
                 testParams = containers.Map({'updateChoice', 'c', ...
                                                'weight', 'a', ...
                                                'nT', 'nR'}, ...
                                                {num2str(i), num2str(j), ...
                                                num2str(k), num2str(l), ...
                                                '100', '10'});
                 mmEVModel(0, testParams);
             end
         end
     end
 end


end

