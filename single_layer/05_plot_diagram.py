import matplotlib.pyplot as plt
import re
import numpy as np

def plot_reaction_energy_diagram():
    """
    Reads energy data from 'plot_data.dat' and plots a reaction coordinate 
    diagram. The plot includes horizontal lines for states and vertical lines 
    representing the energy changes between states.
    """
    
    # 1. Read Data from File
    file_path = 'plot_data.dat'
    try:
        with open(file_path, 'r') as f:
            data_content = f.read()
    except FileNotFoundError:
        print(f"Error: The file '{file_path}' was not found.")
        print("Please ensure the data file is in the same directory as the script.")
        return

    indices = []
    energies = []
    labels = []
    
    # 2. Data Parsing
    for line in data_content.strip().split('\n'):
        if not line.strip():
            continue
        
        # Use regex to safely capture index, energy, and the comment/label
        # It handles the structure: INDEX ENERGY # LABEL
        match = re.match(r'(\d+)\s+([-\d.]+)\s*#\s*(.*)', line.strip())
        if match:
            index = int(match.group(1))
            energy = float(match.group(2))
            label = match.group(3).strip()
            
            indices.append(index)
            energies.append(energy)
            # Clean up the label by replacing underscores with spaces and removing the index prefix
            labels.append(label.replace('_', ' ').replace(f'{index:02d} ', '', 1))
        else:
            print(f"Skipping unparsable line: {line}")

    if not indices:
        print("No valid data points found to plot.")
        return

    # 3. Plot Setup
    plt.figure(figsize=(10, 6), dpi=100)
    
    # 4. Plotting the Steps (States and Transitions)
    # The plot needs horizontal segments for the states and vertical segments for the transitions.
    
    # Iterate through the data points
    for i in range(len(indices)):
        current_x = indices[i]
        current_y = energies[i]
        
        # --- Plot the State (Horizontal Line) ---
        
        # Determine the length of the horizontal line segment
        left_bound = current_x - 0.4
        right_bound = current_x + 0.4
        
        plt.hlines(
            current_y, 
            left_bound, 
            right_bound, 
            color='#1f77b4', # A nice blue color
            linewidth=4,
            zorder=2 # Ensure lines are on top of other elements
        )
        
        # --- Plot the Transition (Vertical Line) ---
        if i < len(indices) - 1:
            next_y = energies[i+1]
            
            # Vertical line is placed at the right boundary of the current state segment
            transition_x = right_bound
            
            plt.vlines(
                transition_x, 
                current_y, 
                next_y, 
                color='gray', 
                linestyle='--', 
                linewidth=1.5,
                zorder=1 # Transitions are slightly behind the states
            )
            
        # --- Add Labels ---
        plt.text(
            current_x, 
            current_y, 
            f'{current_y:.2f}', # Energy value as text
            ha='center', 
            va='bottom' if current_y >= 0 else 'top', 
            fontsize=10, 
            color='black',
            weight='bold'
        )

        # Add state name label below the step
        plt.text(
            current_x, 
            plt.gca().get_ylim()[0] * 0.8, # Position text near the bottom of the plot
            labels[i], 
            ha='center', 
            va='center', 
            fontsize=9, 
            rotation=45, # Rotate for readability
            color='#333333'
        )


    # 5. Final Touches
    
    # Baseline for E=0
    plt.axhline(0, color='red', linestyle=':', linewidth=1.0, zorder=0)

    # Calculate y-axis limits dynamically
    y_min = min(energies)
    y_max = max(energies)
    y_range = y_max - y_min
    
    # Set plot limits (add padding)
    plt.xlim(min(indices) - 0.5, max(indices) + 0.5)
    plt.ylim(y_min - y_range * 0.35, y_max + y_range * 0.15)
    
    # Set titles and labels
    plt.title('Reaction Energy Diagram (Relative Energy)', fontsize=14, pad=20)
    plt.ylabel('Relative Energy (a.u. or kcal/mol)', fontsize=12)
    plt.xlabel('Reaction Coordinate / State Index', fontsize=12)

    # Hide x-axis ticks/labels since custom labels are used
    plt.xticks([]) 

    plt.grid(axis='y', linestyle='dotted', alpha=0.5)
    plt.tight_layout()
    plt.savefig("energy_diagram.jpg")

if __name__ == '__main__':
    plot_reaction_energy_diagram()

