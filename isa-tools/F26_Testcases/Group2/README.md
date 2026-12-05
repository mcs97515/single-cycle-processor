# Bit Packed Physics and Collision Updater
This testcase mimics the physics and collision detection updates for sprites on a screen used in retro video game consoles like the GBA. 
The data on sprite position, velocity, whether or not the sprite is active and if the sprite is grounded is stored in a single word.
This algorithm updates the current x and y position based on the x and y velocities, updates the y velocity to simulated gravity, and 
ensures grounded sprites do not have their y positions changed. Inactive sprites do not have their position or velocities updated. 

The following are the additional instructions this testcase tests for excluding those in bubble sort:

B.GE

LSL

LSR

ADD: Data Register

ANDS: Data Immediate

AND: Data Immediate

XOR: Data Immediate

SUB: Data Immediate

B.LE

NOT: Data Register

AND: Data Register

B.LT

OR: Data Register
