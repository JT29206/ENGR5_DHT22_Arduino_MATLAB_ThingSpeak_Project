% DHT22 Live Temperature and Humidity Plot

clear
clc

%% Serial-port configuration
port = "COM5";       % Change to your Arduino port
baud = 9600;

% Display available serial ports
disp("Available serial ports:")
disp(serialportlist("available"))

% Connect to Arduino
s = serialport(port,baud);
configureTerminator(s,"LF");
flush(s);

%% Create the plotting window
figure( ...
    "Name","Live DHT22 Data", ...
    "NumberTitle","off");

tiledlayout(2,1,"TileSpacing","compact");

% Temperature plot
nexttile
temperatureLine = animatedline( ...
    "Color","r", ...
    "LineWidth",1.5);

title("Live Temperature")
xlabel("Time (seconds)")
ylabel("Temperature (°C)")
grid on

% Humidity plot
nexttile
humidityLine = animatedline( ...
    "Color","b", ...
    "LineWidth",1.5);

title("Live Relative Humidity")
xlabel("Time (seconds)")
ylabel("Humidity (%)")
grid on

%% Begin collecting data
startTime = datetime("now");

disp("Live data stream started.")
disp("Press Ctrl+C in the Command Window to stop.")

%% Live data loop
while true

    if s.NumBytesAvailable > 0

        try
            % Read one line from Arduino
            line = strtrim(readline(s));

            % Separate temperature and humidity
            data = split(line,",");

            % Confirm that two values were received
            if numel(data) == 2

                temperature = str2double(data(1));
                humidity = str2double(data(2));

                % Confirm that both values are valid numbers
                if ~isnan(temperature) && ~isnan(humidity)

                    % Calculate elapsed time
                    elapsedTime = seconds(datetime("now") - startTime);

                    % Add measurements to plots
                    addpoints(temperatureLine,elapsedTime,temperature);
                    addpoints(humidityLine,elapsedTime,humidity);

                    % Display readings in Command Window
                    fprintf("Time: %.1f s | Temperature: %.2f °C | Humidity: %.2f %%\n", ...
                        elapsedTime,temperature,humidity);

                    % Update graphs
                    drawnow limitrate
                end
            end

        catch ME
            warning("Read error: %s",ME.message)
        end
    end

    % Prevent the loop from using excessive processing power
    pause(0.01)
end
