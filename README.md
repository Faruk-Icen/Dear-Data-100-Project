# Dear-Data-Project

For my Dear Data 100 Project I will be recording every time I wait; this can include stuff like waiting for public transport, food, people, or lectures to start.

Each row in my dataset will represent a wait which is at-least a minute long.

I will be assessing and visualising the outcome of the waits and how it relates to mood and what I do while waiting.

## What do the columns represent?

Each row will have 9 different columns which I plan on representing simultaneously;
- Date, the date of the wait
- Time, the time when the wait started
- Place Type, a general location where I waited
- Wait For, what I was waiting for
- Duration, how long I have waited for in minutes
- Mood Start (0-5, 0 being unhappy, 5 being completely satisfied)
- Mood End (0-5)
- Outcome, did I succeed, quit or miss the wait
- Activity, what I do while waiting

## How I will represent this data creatively

For my project I have decided to create a "Mood Garden" which will allow me to explore across gardens and flowers to visualise the patterns in the data of my waiting. Each garden will represent a unique activity that I was doing during my waits and each flower in these gardens will represent the 8 other parameters.

- The date of the wait will be represented by planting the flower on the X-Axis of the garden using the map() function
- The time will also be represented in a similar way on the Y-Axis of the garden
- The place type will be represented by the colour of the petals on each flower
- The wait duration will control the number of petals around the flower
- The activity during the wait will be represented by the stem colour
- The mood of the flower will be represented by the outcome of the the wait (happy, neutral, unhappy)
- The wait for is going to be displayed on a sign next to the flower


## Current Processing prototype

The current Processing sketch is in `DearData100_pde.pde` at the repository root. It loads the waiting dataset from `data/waits.csv`.

The sketch displays seven square gardens, one per activity, in rows of three, three and one. Hovering over a garden smoothly zooms in and centres the view on it. Moving the cursor outside the garden returns to the overview. The mouse wheel scrolls through the gardens. Each row in the CSV creates a `WaitFlower` in its activity's garden:

- The date and time control its position in the garden.
- The petal colour represents the place type.
- The number of petals represents the wait duration.
- The stem colour represents the activity during the wait.
- The number of leaves represents the starting mood, from zero to five.
- The centre colour and expression represent the outcome.

Methods that return values include `dateToKey()`, `timeToMinutes()`, `petalsFromDuration()`, and the colour methods in the `WaitFlower` class.

## How I used SCAMPER

Throughout the development of my Mood Garden project, I applied different aspects of the SCAMPER model to creatively represent my data and improve the user experience.

### Substitute
I substituted traditional graphs and charts with flowers, using their petals, stems, leaves and facial expressions to represent different data parameters.

### Combine
I combined multiple data parameters into a single flower, allowing the user to visualise the duration, location, mood, activity and outcome of a wait simultaneously.

### Adapt
I adapted the natural characteristics of flowers to represent my data. For example, the number of petals represents the duration of a wait, while leaves and falling leaves are used to represent mood.

### Modify
I modified my original design from one large garden into seven separate gardens based on the activities I performed while waiting. I also introduced scrolling, hover zoom and smooth transitions to improve navigation.

### Put to Another Use
I repurposed flowers and gardens as a method of data visualisation rather than using them purely for decorative purposes. This allowed me to represent numerical and emotional data in a more creative way.

### Eliminate
I reduced visual clutter by separating the flowers into different gardens and introducing a tooltip and information mode. This allows the user to access additional information without overcrowding the main visualisation.

### Reverse
I reversed the traditional perception of waiting as wasted time by turning it into an opportunity to collect meaningful data and explore patterns in my behaviour, activities and mood.

## Log
### Week 1:
- Created a Repository
- Created a CSV template for the data I'm recording
- Created a README
- Current Data: 0/100
### Week 2:
- Recorded and uploaded data
- Current Data 24/100
- Came up with a creative way in representing this data 

### Week 3:
- Connected the Processing sketch to the CSV data
- Added methods that return values from the collected data
- Created the first flower prototype based on the collected data
- Current Data: 39/100

### Week 4:
- Worked on methods and improved the program
- Implemented CSV data to the program
- Current Data: 62/100

### Week 5:
- Updated flower method and worked on the main pde
- Current Data: 72/100

### Week 6:
- Current Data: 72/100

### Week 7:
- Split the main garden into separate gardens for each activity
- Used a for loop to arrange the gardens in two columns
- Gave each activity a different stem colour
- Kept the flowers in the original ArrayList and used camel case for variable names
- Current Data: 89/100

### Week 8:
- Added leaves to represent the mood at the start of each wait
- Used one leaf per starting mood point, from zero to five
- Changed the gardens into squares and arranged them in rows of three, three and one
- Added scrolling to view the lower gardens
- Current Data: 89/100

### Week 9:
- Added hover zoom to centre the view on a garden when the cursor moves over it
- Added a smooth transition back to the overview when the cursor leaves
- Tested the camera behaviour across all seven gardens
- Added the final 11 recorded waits and checked the CSV data
- Completed the dataset with 100 observations
- Current Data: 100/100

### Week 10:
- Added a tool tip / info mode to display data
- Leaves falling to display mood end
- Final Testing complete
- Current Data: 100/100
