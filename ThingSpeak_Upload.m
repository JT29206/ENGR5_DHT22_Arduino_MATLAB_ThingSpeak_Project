% DHT22 Arduino-to-ThingSpeak Data Upload

clear
clc

%% Serial-port configuration
port = "COM5";
baud = 9600;

disp("Available serial ports:")
disp(serialportlist("available"))

% Connect to Arduino
s = serialport(port,baud);
configureTerminator(s,"LF");
flush(s);

%% ThingSpeak configuration
channelID = 1234567;                 % Replace with your Channel ID
writeAPIKey = "YOUR_WRITE_API_KEY";  % Never publish the real key

disp("Streaming DHT22 data to ThingSpeak...")
disp("Press Ctrl+C to stop.")

%% Live data loop
while true

    try
        % Remove older readings accumulated during the waiting period
        flush(s);

        % Wait for and read a new Arduino measurement
        line = strtrim(readline(s));

        % Separate temperature and humidity
        data = split(line,",");

        if numel(data) == 2
            temperature = str2double(data(1));
            humidity = str2double(data(2));

            % Upload only valid numerical measurements
            if ~isnan(temperature) && ~isnan(humidity)

                thingSpeakWrite(channelID, ...
                    [temperature,humidity], ...
                    "Fields",[1,2], ...
                    "WriteKey",writeAPIKey);

                fprintf("Sent to ThingSpeak: Temperature = %.2f °C, Humidity = %.2f %%\n", ...
                    temperature,humidity);

                % Wait before the next ThingSpeak update
                pause(20)
            end
        end

    catch ME
        warning("Upload error: %s",ME.message)
        pause(5)
    end
end
