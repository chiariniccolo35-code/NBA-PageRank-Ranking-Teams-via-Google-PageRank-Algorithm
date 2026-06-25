clear all; close all; clc

% We save all the datas regarding the matches of the regular season from
% the middle of october to the middle of april in a matrix of cells

  file_inds = 1:7;
  for j = 1 : length(file_inds)
      %
      A0{j} = readtable( sprintf("NBA_RegularSeason_2023_2024/month_%d.csv",file_inds(j)) );
  end

% We save the teams of the NBA
  teams = unique( [A0{1}.Visitor_Neutral,A0{1}.Home_Neutral] );
  teams = string(teams);

  % Squadre Eastern Conference
    eastern = string( { ...
      'Atlanta Hawks', 'Boston Celtics', 'Brooklyn Nets', 'Charlotte Hornets', ...
      'Chicago Bulls', 'Cleveland Cavaliers', 'Detroit Pistons', ...
      'Indiana Pacers', 'Miami Heat', 'Milwaukee Bucks', ...
      'New York Knicks', 'Orlando Magic', 'Philadelphia 76ers', ...
      'Toronto Raptors', 'Washington Wizards'}' );
  % Squadre Western Conference
    western = setdiff(teams, eastern);

% We set a boolean variable
  Decider = 0;

% We save also the truncated names
  truncated_teams = cell(size(teams));
  for i = 1:length(teams)
      %
      space_pos = strfind(teams{i}, ' ');
      if ~isempty(space_pos)
          truncated_teams{i} = teams{i}(1:space_pos(1)-1);
      else
          truncated_teams{i} = teams{i};
      end
  end

% Probability of following a link
  alpha = 0.85;

% Now we construct the  Adjency matrix A and the degree matrix D for every
% month, we start initializing them to zero. 
  A = zeros(length(teams)); teams_pi_distr = [];

  for i = 1 : length(file_inds)
      %
      for j = 1 : height(A0{i})
          %
          visitor_team = A0{i}.Visitor_Neutral{j};
          home_team    = A0{i}.Home_Neutral{j};

          visitor_idx = find(strcmp(teams, visitor_team));
          home_idx    = find(strcmp(teams, home_team));

          if( A0{i}.PTS(j) > A0{i}.PTS_1(j) ) %PTS sono punti dei visitor, quindi se vincono i visitor
              %
              A(home_idx,visitor_idx) = A(home_idx,visitor_idx) + 1;
          else
              A(visitor_idx,home_idx) = A(visitor_idx,home_idx) + 1;
          end
          %
      end

      for k = 1 : length(teams)
        %
        if( sum(A(k,:)) == 0 )
            %
            A(k,:) = 1/length(teams);
        end
      end

      E = 1/length(teams) * ones( length(teams) );

      % 
      P = alpha * (A ./ sum(A,2) )+ (1 - alpha) * E;            % Stochastic irriducible and aperiodic Markov matrix.

      [V, D, W] = eig(P);

      sum_to_normalize = sum( abs(real(W(:,1))) );

      teams_pi_distr = [ teams_pi_distr, abs(real(W(:,1))) / sum_to_normalize ];

  end
  teams_pi_distr = [teams, teams_pi_distr(:,end)];

% PageRank distribution
  if( Decider == 1 )
      %
      %
      for k = 1 : length(teams)
          %
          %
          D(k,k) = sum(A(k,:));
      end 
      teams_pi_distr = lsqr( ( D - alpha*A )', D * ones(length(teams),1) );
      sum_to_normalize =  sum(teams_pi_distr);

      teams_pi_distr =[teams, teams_pi_distr / sum_to_normalize;];

  end

% Now we construc the matrix of the real win and loose of each team during
% the season
  A1 = zeros(length(teams)); 

  for i = 1 : length(file_inds)
      %
      for j = 1 : height(A0{i})
          %
          visitor_team = A0{i}.Visitor_Neutral{j};
          home_team    = A0{i}.Home_Neutral{j};

          visitor_idx = find(strcmp(teams, visitor_team));
          home_idx    = find(strcmp(teams, home_team));

          if( A0{i}.PTS(j) > A0{i}.PTS_1(j) ) %PTS sono punti dei visitor, quindi se vincono i visitor
              %
              A1(home_idx,visitor_idx) = A1(home_idx,visitor_idx) + 1;
          else
              A1(visitor_idx,home_idx) = A1(visitor_idx,home_idx) + 1;
          end
          %
      end
      %
  end
  win_lose_percentage       =  (sum(A1,1))' / 82;
  teams_win_lose_percentage = [ teams, win_lose_percentage ];

% Compute two tables, one about the eastern conference and the other related
% to the western conference; We write the real ranking based on the
% percentage winning of each team and the one obtained thanks to the
% PageRank.

  % Eastern Table
    classifica_eastern = [];
    pi_eastern = [];
    for i = 1 : length(eastern)
        %
        for j = 1 : length(teams)
            % 
            if(strcmp(eastern(i),teams(j)) == 1)
                %
                %
                classifica_eastern = [classifica_eastern;teams_win_lose_percentage(j,:)];
                pi_eastern = [pi_eastern; teams_pi_distr(j,:)];

            end
        end
    end

  % Western
    classifica_western = [];
    pi_western = [];
    for i = 1 : length(western)
        %
        for j = 1 : length(teams)
            % 
            if(strcmp(western(i),teams(j)) == 1)
                %
                %
                classifica_western = [classifica_western;teams_win_lose_percentage(j,:)];
                pi_western = [pi_western; teams_pi_distr(j,:)];
            end
        end
    end

% Now we want to sorth both of classifics

  % Eastern
    eastern_win_perc = (classifica_eastern(:,2));
    [~,index] = sort(eastern_win_perc,'descend');
    sorted_eastern_classifica = [eastern(index), sort(eastern_win_perc,'descend')];

    eastern_pi_distr = pi_eastern(:,2);
    [~,index] = sort(eastern_pi_distr,'descend');
    sorted_pi_eastern = [eastern(index),sort(eastern_pi_distr,'descend') ];

  % Weastern
    western_win_perc = (classifica_western(:,2));
    [~,index] = sort(western_win_perc,'descend');
    sorted_western_classifica = [western(index), sort(western_win_perc,'descend')];

    western_pi_distr = pi_western(:,2);
    [~,index] = sort(western_pi_distr,'descend');
    sorted_pi_western = [western(index),sort(western_pi_distr,'descend') ];

fprintf("Eastern:\n")
disp( [sorted_eastern_classifica(:,1), sorted_pi_eastern(:,1)] )

fprintf("Western:\n")
disp( [sorted_western_classifica(:,1), sorted_pi_western(:,1)] )
  







