function TextSummarizerGUI

% ---------------- GUI WINDOW ----------------
fig = uifigure('Name','Text Summarizer & Flashcard Generator',...
               'Position',[100 100 900 600]);

uilabel(fig,'Text','📥 Paste Your Text Here:',...
    'Position',[20 560 300 22],'FontSize',12);

inputArea = uitextarea(fig,...
    'Position',[20 350 860 200]);

uilabel(fig,'Text','Summary Sentences:',...
    'Position',[20 315 130 22]);

countField = uieditfield(fig,'numeric',...
    'Position',[160 315 60 22],'Value',3);

uibutton(fig,'Text','Generate Summary',...
    'Position',[240 315 150 30],...
    'ButtonPushedFcn', @(~,~) generateSummary());

uibutton(fig,'Text','Save to File',...
    'Position',[410 315 120 30],...
    'ButtonPushedFcn', @(~,~) saveToFile());

uilabel(fig,'Text','📤 Output:',...
    'Position',[20 285 200 22],'FontSize',12);

outputArea = uitextarea(fig,...
    'Position',[20 20 860 260],'Editable','off');

% =====================================================
    function generateSummary()

        text = strjoin(inputArea.Value,' ');
        if isempty(strtrim(text))
            outputArea.Value = {'⚠ Please enter some text.'};
            return
        end

        % ---------- PREPROCESS ----------
        sentences = split(text,'.');
        sentences = strtrim(sentences);
        sentences(cellfun('isempty',sentences)) = [];

        stopWords = {'the','is','and','of','in','to','a','with',...
                     'for','this','it','by','an','are','as'};

        N = length(sentences);
        scores = zeros(1,N);

        % ---------- TF-IDF ----------
        for i = 1:N
            clean = lower(regexprep(sentences{i},'[^\w\s]',''));
            words = split(clean);
            words = words(~ismember(words,stopWords));

            for j = 1:length(words)
                w = words{j};

                tf = sum(strcmp(words,w));
                df = sum(cellfun(@(s) contains(lower(s),w), sentences));

                if df > 0
                    idf = log(N/df);
                else
                    idf = 0;
                end

                scores(i) = scores(i) + tf*idf;
            end
        end

        % ---------- SUMMARY ----------
        k = min(round(countField.Value),N);
        [~,idx] = maxk(scores,k);
        idx = sort(idx);
        summary = sentences(idx);

        % ---------- OUTPUT ----------
        lines = {};
        lines{end+1} = '🔹 SUMMARY';
        lines{end+1} = '-----------------';
        lines{end+1} = strjoin(summary,'. ');
        lines{end+1} = '';
        lines{end+1} = '📘 FLASHCARDS';
        lines{end+1} = '-----------------';

        for i = 1:length(summary)
            s = summary{i};

            if contains(s,' is ')
                p = split(s,' is ');
                q = ['What is ' strtrim(p{1}) '?'];
                a = strtrim(p{2});
            else
                wds = split(s);
                mid = ceil(length(wds)/2);
                q = strjoin([wds(1:mid-1); {'_____'}; wds(mid+1:end)],' ');
                a = wds{mid};
            end

            lines{end+1} = '';
            lines{end+1} = ['Q: ' q];
            lines{end+1} = ['A: ' a];
        end

        outputArea.Value = lines;
    end

% =====================================================
    function saveToFile()
        [file,path] = uiputfile('*.txt','Save Output');
        if isequal(file,0); return; end
        fid = fopen(fullfile(path,file),'w');
        fprintf(fid,'%s\n',outputArea.Value{:});
        fclose(fid);
        uialert(fig,'Saved successfully!','Success');
    end
end
