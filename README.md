# ENGR 5: DHT22 Arduino–MATLAB–ThingSpeak Project

## Project overview

This project demonstrates how to acquire temperature and humidity measurements from a DHT22 sensor using an Arduino, send the readings to MATLAB through serial communication, display the measurements in real time, and upload the data to a ThingSpeak IoT channel.

The project supports both MATLAB Desktop and MATLAB Online.

## System architecture

```text
DHT22 Sensor
     ↓
Arduino
     ↓ USB serial communication
MATLAB Desktop or MATLAB Online
     ↓ Internet
ThingSpeak IoT Channel
```

![Project block diagram](Block%20Diagram.png)

## Learning objectives

After completing this project, students should be able to:

- Interface a DHT22 temperature and humidity sensor with an Arduino.
- Read sensor measurements using an Arduino program.
- Transmit data through USB serial communication.
- Read and process serial data in MATLAB.
- Create real-time temperature and humidity plots.
- Upload sensor measurements to a ThingSpeak channel.
- Use GitHub to manage and share an engineering project.

## Repository files

| File | Description |
|---|---|
| `DHT22_Serial.ino` | Arduino program that reads the DHT22 sensor and sends the measurements through the serial port |
| `Read_Serial_Data.m` | Reads temperature and humidity values from the Arduino |
| `Live_Plot.m` | Displays real-time temperature and humidity plots |
| `ThingSpeak_Upload.m` | Sends temperature and humidity readings to ThingSpeak |
| `Setup_GitHub_Connection.md` | Instructions for connecting MATLAB Online to GitHub |
| `Block Diagram.png` | Diagram showing the project’s data flow |
| `README.md` | Project description and setup instructions |

## Required hardware

- Arduino Uno, Mega, Nano, or compatible board
- DHT22 temperature and humidity sensor
- 10 kΩ resistor for a bare DHT22 sensor
- Breadboard
- Jumper wires
- USB data cable
- Computer with an internet connection

> A three-pin DHT22 module may already contain a pull-up resistor. A bare four-pin DHT22 sensor normally requires a 10 kΩ resistor between the VCC and DATA pins.

## Software requirements

- Arduino IDE
- Adafruit DHT Sensor Library
- Adafruit Unified Sensor Library
- MATLAB Desktop or MATLAB Online
- MATLAB Connector for Hardware Connectivity when using MATLAB Online
- MathWorks account
- ThingSpeak account
- GitHub account

## Arduino and DHT22 wiring

Connect the sensor as follows:

| DHT22 connection | Arduino connection |
|---|---|
| VCC or `+` | 5 V |
| DATA or OUT | Digital pin 2 |
| GND or `-` | GND |

For a bare DHT22 sensor, connect a 10 kΩ resistor between VCC and DATA.

## Step 1: Install the Arduino libraries

Open the Arduino IDE and select:

```text
Sketch → Include Library → Manage Libraries
```

Install:

1. **DHT Sensor Library** by Adafruit
2. **Adafruit Unified Sensor**

## Step 2: Upload the Arduino program

1. Connect the Arduino to the computer with a USB data cable.
2. Open `DHT22_Serial.ino` in the Arduino IDE.
3. Select the correct Arduino board:

   ```text
   Tools → Board
   ```

4. Select the correct serial port:

   ```text
   Tools → Port
   ```

5. Upload the program to the Arduino.
6. Open Serial Monitor temporarily to confirm that readings are being produced.

The Arduino should send data in this format:

```text
24.70,56.30
```

The first value is temperature in degrees Celsius, and the second value is relative humidity in percent.

Close Serial Monitor before connecting MATLAB. The Arduino Serial Monitor and MATLAB cannot normally use the same serial port simultaneously.

## Step 3: Configure MATLAB Online

If you are using MATLAB Desktop, continue to the next section.

For MATLAB Online:

1. Open [MATLAB Online](https://matlab.mathworks.com/).
2. Sign in using your MathWorks account.
3. Connect the Arduino to the same computer on which the web browser is running.
4. Install **MATLAB Connector for Hardware Connectivity**.
5. Go to your command window: >>arduinosetup
6. Start MATLAB Connector and allow it to access the Arduino’s serial port.
7. In MATLAB Online, check the available ports:

   ```matlab
   serialportlist("available")
   ```

A Windows computer may return something similar to:

```text
"COM5"
```

The MATLAB Support Package for Arduino Hardware is not required for this project because the Arduino sketch reads the DHT22 sensor and MATLAB receives the measurements using `serialport`.

## Step 4: Read the Arduino data in MATLAB

Open `Read_Serial_Data.m`.

Change the port name to the port assigned to your Arduino:

```matlab
port = "COM5";
baudRate = 9600;
```

Create the serial connection:

```matlab
s = serialport(port,baudRate);
configureTerminator(s,"LF");
flush(s);
```

Read and separate the two values:

```matlab
line = strtrim(readline(s));
values = split(line,",");

temperature = str2double(values(1));
humidity = str2double(values(2));

fprintf("Temperature: %.2f °C\n",temperature)
fprintf("Humidity: %.2f %%\n",humidity)
```

The MATLAB baud rate must match the Arduino baud rate:

```cpp
Serial.begin(9600);
```

## Step 5: Display live plots

Run:

```matlab
Live_Plot
```

The program should:

- Read temperature and humidity measurements.
- Store the measurements in arrays.
- Update the graphs continuously.
- Display the most recent sensor values.

Press `Ctrl + C` in the MATLAB Command Window to stop the program.

Release the serial port when finished:

```matlab
clear s
```

## Step 6: Create a ThingSpeak channel

1. Go to [ThingSpeak](https://thingspeak.com/).
2. Sign in using your MathWorks account.
3. Select **Channels → My Channels**.
4. Click **New Channel**.
5. Enter a channel name.
6. Enable the following fields:

   - **Field 1:** Temperature (°C)
   - **Field 2:** Humidity (%)

7. Save the channel.
8. Copy the following information:

   - Channel ID
   - Write API Key

> Never publish or commit your actual Write API Key to a public GitHub repository.

## Step 7: Configure the ThingSpeak MATLAB program

Open `ThingSpeak_Upload.m` and replace the example information:

```matlab
channelID = 1234567;
writeKey = "YOUR_WRITE_API_KEY";
```

Enter the correct serial port:

```matlab
port = "COM5";
baudRate = 9600;
```

The data can be uploaded using:

```matlab
thingSpeakWrite(channelID,[temperature,humidity], ...
    "Fields",[1,2], ...
    "WriteKey",writeKey);
```

Use a delay between uploads to avoid updating the channel too frequently:

```matlab
pause(20)
```

Run:

```matlab
ThingSpeak_Upload
```

Open the ThingSpeak channel to observe the temperature and humidity graphs.

## Complete MATLAB example

```matlab
% Arduino serial-port settings
port = "COM5";
baudRate = 9600;

% ThingSpeak settings
channelID = 1234567;
writeKey = "YOUR_WRITE_API_KEY";

% Connect to the Arduino
s = serialport(port,baudRate);
configureTerminator(s,"LF");
flush(s);

disp("Reading DHT22 data and sending it to ThingSpeak...")

while true
    line = strtrim(readline(s));
    values = split(line,",");

    if numel(values) == 2
        temperature = str2double(values(1));
        humidity = str2double(values(2));

        if ~isnan(temperature) && ~isnan(humidity)
            fprintf("Temperature: %.2f °C, Humidity: %.2f %%\n", ...
                temperature,humidity);

            thingSpeakWrite(channelID,[temperature,humidity], ...
                "Fields",[1,2], ...
                "WriteKey",writeKey);

            disp("Data uploaded to ThingSpeak.")
            pause(20)
        end
    end
end
```

## Common problems and solutions

### Arduino port does not appear

Run:

```matlab
serialportlist("available")
```

If no port appears:

- Confirm that the USB cable supports data transfer.
- Try another USB port.
- Confirm that the Arduino driver is installed.
- Restart MATLAB Connector.
- Disconnect and reconnect the Arduino.

### Serial port is already in use

Close:

- Arduino Serial Monitor
- Arduino Serial Plotter
- Any other MATLAB script using the port

Then run:

```matlab
clear s
```

Reconnect using:

```matlab
s = serialport("COM5",9600);
```

### MATLAB receives incomplete or invalid data

Confirm that the Arduino sends only:

```text
temperature,humidity
```

For example:

```text
23.80,51.20
```

Use:

```matlab
flush(s)
```

before beginning data acquisition.

### Sensor returns `NaN`

Check:

- DHT22 wiring
- Arduino pin number
- Sensor type declaration
- Adafruit library installation
- Pull-up resistor
- Power and ground connections

### ThingSpeak does not display data

Check:

- Channel ID
- Write API Key
- Internet connection
- Field numbers
- Upload interval

Do not include extra spaces when copying the Write API Key.

## Using this repository in MATLAB Online

### Fork the repository

1. Sign in to your GitHub account.
2. Open the project repository.
3. Click **Fork**.
4. Create a copy under your own GitHub account.

### Clone into MATLAB Online

1. Open MATLAB Online.
2. Go to the MATLAB Drive home page.
3. Select **New → Git Clone**.
4. Enter the URL of your fork:

   ```text
   https://github.com/YOUR_USERNAME/ENGR5_DHT22_Arduino_MATLAB_ThingSpeak_Project.git
   ```

5. Complete the clone operation.
6. Open the cloned folder and run the MATLAB scripts.

## Git commands

Check the repository status:

```matlab
!git status
```

Add modified files:

```matlab
!git add .
```

Commit the changes:

```matlab
!git commit -m "Update Arduino MATLAB ThingSpeak project"
```

Push the changes:

```matlab
!git push origin main
```

Use GitHub’s supported authentication process when MATLAB requests authorization. Do not place a personal access token directly inside a repository URL because it may expose the token in command history or configuration files.

## Project extensions

Students may extend this project by:

- Adding a heat-index calculation.
- Displaying temperature in Fahrenheit.
- Adding warning limits for high temperature or humidity.
- Controlling an LED, fan, or buzzer.
- Creating a MATLAB App Designer dashboard.
- Downloading and analyzing historical ThingSpeak measurements.
- Comparing indoor and outdoor environmental conditions.
- Adding another environmental sensor.

## Safety and privacy

- Disconnect power before changing the circuit.
- Verify sensor voltage requirements before connecting it.
- Do not expose the ThingSpeak Write API Key.
- Do not commit passwords, access tokens, or private credentials to GitHub.
- Use a private ThingSpeak channel when measurements should not be publicly accessible.

## Project author

**Abiodun Emmanuel Abioye**  
ENGR 5 – Programming and Problem Solving in MATLAB

## License

This repository is intended for educational use. Students may modify and extend the project while providing appropriate attribution.
