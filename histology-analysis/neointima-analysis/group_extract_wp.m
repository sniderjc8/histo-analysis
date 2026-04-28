clc; clear all; close all;

% Select folders that contain all data to be processed
studies = uipickfiles;    studies = studies';

for NN = 1:length(studies);
    
    % Find names of exp types in current group
    files = dir(studies{NN});     dirs = {files.isdir}';                      files = {files.name}';
    types = files(3:end);      dirs = logical(cell2mat(dirs(3:end)));      types = types(dirs);
    
    for MM = 1:length(types)
        
        % Find names of exp conditions in current type
        files = dir(strcat(studies{NN},'\',types{MM}));     dirs = {files.isdir}';                      files = {files.name}';
        conds = files(3:end);                             dirs = logical(cell2mat(dirs(3:end)));      conds = conds(dirs);

        [type,rem] = strtok(fliplr(strcat(studies{NN},'\',types{MM})),'\');    type  = fliplr(type);
        [study,rem] = strtok(rem,'\');                                         study = fliplr(study);   %#ok
        
        fprintf('%s - %s...',study,type);
        
        for JJ = 1:length(conds);
            
            % Update current file path
            pdir = strcat(studies{NN},'\',types{MM},'\',conds{JJ},'\');
            
            % Find names of all condition folders in group folder
            files = dir(pdir);          dirs = {files.isdir}';                      files = {files.name}';
            names = files(3:end);       dirs = logical(cell2mat(dirs(3:end)));      names = names(dirs);
            
            % Exclude folders that begin with underscore
            rem = zeros(length(names),1);
            for KK = 1:length(names);
                if strfind(names{KK},'_');
                    rem(KK) = 1;
                end
            end
            rem = logical(rem);     names = names(~rem);
            
            % Get condition name...
            cname = fliplr(strtok(fliplr(pdir),'\'));
            
            % Compile results from each sample...
            if ~isempty(names);
                
                wp = [];    wpn = [];
                for II = 1:length(names);
                    
                    % Update current file path
                    sdir = strcat(pdir,'\',names{II},'\');
                    
                    % Get sample name...
                    sname = fliplr(strtok(fliplr(sdir),'\'));
                    
                    % Update current file path
                    sdir = strcat(sdir,'EVG\');
                    
                    if isdir(sdir)
                        % Find names of all sample folders in current condition folder
                        files = dir(sdir);         dirs = {files.isdir}';                      files = {files.name}';
                        imgs = files(3:end);       dirs = logical(cell2mat(dirs(3:end)));      imgs  = imgs(dirs);
                        
                        % Exclude folders that begin with underscore
                        rem = zeros(length(imgs),1);
                        for KK = 1:length(imgs);
                            if strfind(imgs{KK},'_') == 1;
                                rem(KK) = 1;
                            end
                        end
                        rem = logical(rem);     imgs = imgs(~rem);
                        
                        % Compile results from each image...
                        if ~isempty(imgs)
                            
                            for KK = 1:length(imgs)
                                
                                % Update current file path
                                idir = strcat(sdir,'\',imgs{KK},'\');
                                
                                iname = fliplr(strtok(fliplr(idir),'\'));
                                temp = importdata(strcat(idir,iname,'_wall percentage.mat'));    temp_i(KK,:) = cat(2,temp,(temp(1)/temp(2)));
                                temp_n{KK,1} = sname;
                            end
                            
                            wpavg(II,:) = mean(temp_i);
                            wpavgn{II,1} = sname;
                            wp = cat(1,wp,temp_i);
                            wpn = cat(1,wpn,temp_n);
                            clear temp_i temp_n
                            
                        end
                    end
                end
                
                idxi_I = (wp(:,1) > prctile(wp(:,1),50) + 1.5*(prctile(wp(:,1),75)-prctile(wp(:,1),25)) | wp(:,1) < prctile(wp(:,1),50) - 1.5*(prctile(wp(:,1),75)-prctile(wp(:,1),25)));
                idxi_M = (wp(:,2) > prctile(wp(:,2),50) + 1.5*(prctile(wp(:,2),75)-prctile(wp(:,2),25)) | wp(:,2) < prctile(wp(:,2),50) - 1.5*(prctile(wp(:,2),75)-prctile(wp(:,2),25)));
                idxi_T = (wp(:,4) > prctile(wp(:,4),50) + 1.5*(prctile(wp(:,4),75)-prctile(wp(:,4),25)) | wp(:,4) < prctile(wp(:,4),50) - 1.5*(prctile(wp(:,4),75)-prctile(wp(:,4),25)));
                idxi_R = (wp(:,8) > prctile(wp(:,8),50) + 1.5*(prctile(wp(:,8),75)-prctile(wp(:,8),25)) | wp(:,8) < prctile(wp(:,8),50) - 1.5*(prctile(wp(:,8),75)-prctile(wp(:,8),25)));
                
                cIn = wpn(~idxi_I,:);   cIwp = wp(~idxi_I,1);
                cMn = wpn(~idxi_M,:);   cMwp = wp(~idxi_M,2);
                cTn = wpn(~idxi_T,:);   cTwp = wp(~idxi_T,4);
                cRn = wpn(~idxi_R,:);   cRwp = wp(~idxi_R,8);
                
                nm = unique(cRn);
                
                wpavgI = [];
                wpavgM = [];
                wpavgT = [];
                wpavgR = [];
                for KK = 1:length(nm);
                    
                    temp = [];
                    for II = 1:length(cIn);
                        if ~isempty(strfind(cIn{II},nm{KK}))
                            temp = cat(1,temp,cIwp(II));
                        end
                    end
                    wpavgI = cat(1,wpavgI,mean(temp));
                    
                    temp = [];
                    for II = 1:length(cMn);
                        if ~isempty(strfind(cMn{II},nm{KK}))
                            temp = cat(1,temp,cMwp(II));
                        end
                    end
                    wpavgM = cat(1,wpavgM,mean(temp));
                    
                    temp = [];
                    for II = 1:length(cTn);
                        if ~isempty(strfind(cTn{II},nm{KK}))
                            temp = cat(1,temp,cTwp(II));
                        end
                    end
                    wpavgT = cat(1,wpavgT,mean(temp));
                    
                    temp = [];
                    for II = 1:length(cRn);
                        if ~isempty(strfind(cRn{II},nm{KK}))
                            temp = cat(1,temp,cRwp(II));
                        end
                    end
                    wpavgR = cat(1,wpavgR,mean(temp));
                    
                end
                
                idxn = ((isfinite(wpavgI) + isfinite(wpavgM) + isfinite(wpavgT) + isfinite(wpavgR)) == 4);
                wpavgn = wpavgn(idxn);
                wpavgI = wpavgI(idxn);
                wpavgM = wpavgM(idxn);
                wpavgT = wpavgT(idxn);
                wpavgR = wpavgR(idxn);
                
                idxi_I = (wpavgI > prctile(wpavgI,50) + 1.5*(prctile(wpavgI,75)-prctile(wpavgI,25)) | wpavgI < prctile(wpavgI,50) - 1.5*(prctile(wpavgI,75)-prctile(wpavgI,25)));
                idxi_M = (wpavgM > prctile(wpavgM,50) + 1.5*(prctile(wpavgM,75)-prctile(wpavgM,25)) | wpavgM < prctile(wpavgM,50) - 1.5*(prctile(wpavgM,75)-prctile(wpavgM,25)));
                idxi_T = (wpavgT > prctile(wpavgT,50) + 1.5*(prctile(wpavgT,75)-prctile(wpavgT,25)) | wpavgT < prctile(wpavgT,50) - 1.5*(prctile(wpavgT,75)-prctile(wpavgT,25)));
                idxi_R = (wpavgR > prctile(wpavgR,50) + 1.5*(prctile(wpavgR,75)-prctile(wpavgR,25)) | wpavgR < prctile(wpavgR,50) - 1.5*(prctile(wpavgR,75)-prctile(wpavgR,25)));
 
                eval(strcat('output.',cname,'.name.all = wpn;'));
                eval(strcat('output.',cname,'.name.all_clean.intima = cIn;'));
                eval(strcat('output.',cname,'.name.all_clean.media = cMn;'));
                eval(strcat('output.',cname,'.name.all_clean.total = cTn;'));
                eval(strcat('output.',cname,'.name.all_clean.ratio = cRn;'));
                eval(strcat('output.',cname,'.name.avg = wpavgn;'));
                eval(strcat('output.',cname,'.name.avg_clean = wpavgn;'));
                eval(strcat('output.',cname,'.wp.all = wp;'));
                eval(strcat('output.',cname,'.wp.all_clean.intima = cIwp;'));
                eval(strcat('output.',cname,'.wp.all_clean.media = cMwp;'));
                eval(strcat('output.',cname,'.wp.all_clean.total = cTwp;'));
                eval(strcat('output.',cname,'.wp.all_clean.ratio = cRwp;'));
                eval(strcat('output.',cname,'.wp.avg = wpavg;'));
                eval(strcat('output.',cname,'.wp.avg_clean.wp = cat(2,wpavgI,wpavgM,wpavgT,wpavgR);'));
                eval(strcat('output.',cname,'.wp.avg_clean.out = cat(2,idxi_I,idxi_M,idxi_T,idxi_R);'));
                
            end
            
            clear wp wpn wpavg wpavgn cIn cMn cTn cRn cIwp cMwp cTwp cRwp wpavgI wpavgM wpavgT wpavgR
        end
        
        sidx = strfind(studies,study);
        save(strcat(studies{NN},'\',study,'_',type,'_res.mat'),'output')
        
        fprintf('Done\n');

        clear output
        
    end
    
end

clearvars