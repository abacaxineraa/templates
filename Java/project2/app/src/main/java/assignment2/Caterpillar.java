package assignment2;

import java.awt.Color;
import java.util.Random;

import assignment2.food.*;

public class Caterpillar {
	// All the fields have been declared public for testing purposes
	public Segment head;
	public Segment tail;
	public int length;
	public EvolutionStage stage;

	public MyStack<Position> positionsPreviouslyOccupied;
	public int goal;
	public int turnsNeededToDigest;

	public static Random randNumGenerator = new Random(1);

	public Caterpillar(Position p, Color c, int goal) {
		this.head = new Segment(p, c);
		this.tail = this.head;
		this.length = 1;
		this.stage = EvolutionStage.FEEDING_STAGE;

		this.positionsPreviouslyOccupied = new MyStack<>();
		this.goal = goal;
		this.turnsNeededToDigest = 0;
	}

	public EvolutionStage getEvolutionStage() {
		return this.stage;
	}

	public Position getHeadPosition() {
		return this.head.position;
	}

	public int getLength() {
		return this.length;
	}

	public Color getSegmentColor(Position p) {
		Segment chk = this.head;
		while (chk != null) {
			if (chk.position.equals(p)) {
				return chk.color;
			}
			chk = chk.next;
		}
		return null;
	}

	public Color[] getColors() {
		Color[] cs = new Color[this.length];
		Segment chk = this.head;
		for (int i = 0; i < this.length; i++) {
			cs[i] = chk.color;
			chk = chk.next;
		}
		return cs;
	}

	public Position[] getPositions() {
		Position[] ps = new Position[this.length];
		Segment chk = this.head;
		for (int i = 0; i < this.length; i++) {
			ps[i] = chk.position;
			chk = chk.next;
		}
		return ps;
	}

	public void move(Position p) {
		// Reachability
		if (Position.getDistance(this.head.position, p) != 1) {
			throw new IllegalArgumentException(
					"The new position is not orthogonally connected to the head's current position.");
		}

		// Collision
		Segment current = this.head;
		while (current != null) {
			if (current.position.equals(p)) {
				this.stage = EvolutionStage.ENTANGLED;
				return;
			}
			current = current.next;
		}

		// Update stack
		this.positionsPreviouslyOccupied.push(this.tail.position);

		// Update positions
		Position posToGoTo = p;
		current = this.head;
		while (current != null) {
			Position tempPos = current.position;
			current.position = posToGoTo;
			posToGoTo = tempPos;
			current = current.next;
		}

		// EXTRA DIGESTION

		if (turnsNeededToDigest > 0) {
			// Add new segment at tail with random color to the tail
			Color randomColor = GameColors.SEGMENT_COLORS[randNumGenerator.nextInt(GameColors.SEGMENT_COLORS.length)];

			Position newSegPos = this.positionsPreviouslyOccupied.pop();
			Segment newSegment = new Segment(newSegPos, randomColor);

			// Link the new segment
			this.tail.next = newSegment;
			this.tail = newSegment;

			this.turnsNeededToDigest--;
			this.length++;

			// Update stage if needed
			if (this.length >= this.goal) {
				this.stage = EvolutionStage.BUTTERFLY;
			} else if (this.turnsNeededToDigest <= 0) {
				this.stage = EvolutionStage.FEEDING_STAGE;
			}
		}

	}

	// adds a new segment at the tail with the fruit's color
	public void eat(Fruit f) {
		Position newPos = this.positionsPreviouslyOccupied.pop();
		Segment newSegment = new Segment(newPos, f.getColor());
		this.tail.next = newSegment;
		this.tail = newSegment;
		this.length++;

			if (this.length >= this.goal) {
				this.stage = EvolutionStage.BUTTERFLY;
				return;
			}
	
	}

	// the caterpillar moves one step backwards because of sourness
	public void eat(Pickle p) {
		Segment current = this.head;
		while (current.next != null) {
			Position posToGoTo = current.next.position;
			current.position = posToGoTo;
			current = current.next;
		}
		this.tail.position = this.positionsPreviouslyOccupied.pop();
	}

	// all the caterpillar's colors shuffle around
	public void eat(Lollipop lolly) {
		Color[] colors = new Color[this.length];
		Segment current = this.head;
		int index = 0;
		while (current != null) {
			colors[index] = current.color;
			current = current.next;
			index++;
		}

		// Fisher-Yates shuffle
		for (int i = colors.length - 1; i > 0; i--) {
			int j = randNumGenerator.nextInt(i + 1); // +1 because upper bound is exclusive
			// Swap colors[i] and colors[j]
			Color temp = colors[i];
			colors[i] = colors[j];
			colors[j] = temp;
		}

		current = this.head;
		index = 0;

		while (current != null) {
			current.color = colors[index];
			current = current.next;
			index++;
		}

	}

	// brain freeze!!
	// It reverses and its (new) head turns blue
	public void eat(IceCream gelato) {
		Segment prev = null;
		Segment current = this.head;
		this.tail = this.head;
		while (current != null) {
			Segment nextSegment = current.next;
			current.next = prev;
			prev = current;
			current = nextSegment;
		}
		this.head = prev;
		this.head.color = GameColors.BLUE;

		this.positionsPreviouslyOccupied = new MyStack<>();
	}

	// the caterpillar embodies a slide of Swiss cheese loosing half of its
	// segments.
	public void eat(SwissCheese cheese) {
    Segment current = this.head;
    MyStack<Position> lostPositions = new MyStack<>();
	MyStack<Position> tempPositions = new MyStack<>();
	MyStack<Position> temp2Positions = new MyStack<>();

	int i = 0;
	while (current != null && (this.length+1)/2>i) {
		tempPositions.push(current.position);
		current = current.next;
		i++;
	}
	while (current != null && this.length>i) {
		lostPositions.push(current.position);
		current = current.next;
		i++;
	}

	while (!tempPositions.empty()) {
		temp2Positions.push(tempPositions.pop());
	}
	temp2Positions.pop(); 

	current = this.head;
    while (current != null && current.next != null) {
        current.next = current.next.next;
		if (current.next == null) {
			break;
		}

		if (temp2Positions.empty()) {
			current.next = null;
			break;
		}
		current.next.position = temp2Positions.pop();
        current = current.next;
		tail = current;

	}

    while (!lostPositions.empty()) {
        this.positionsPreviouslyOccupied.push(lostPositions.pop());
    }

    this.length = (this.length + 1) / 2;
}

	public void eat(Cake cake) {// not able to use size in MyStack...
		this.stage = EvolutionStage.GROWING_STAGE;
		int energy = cake.getEnergyProvided();

		while (energy > 0 && !this.positionsPreviouslyOccupied.empty()) {
			Color randomColor = GameColors.SEGMENT_COLORS[randNumGenerator.nextInt(GameColors.SEGMENT_COLORS.length)];

			// Add new segment at tail from most recent free position
			Position newPos = this.positionsPreviouslyOccupied.peek();
			
			boolean occupied = false;
        	Segment current = this.head;
      	    while (current != null) {
         	    if (current.position.equals(newPos)) {
            	    occupied = true;
                break;
            }
            current = current.next;
        }
        if (occupied) {
            break; 
        }
			this.positionsPreviouslyOccupied.pop();
			Segment newSegment = new Segment(newPos, randomColor);
			this.tail.next = newSegment;
			this.tail = newSegment;
			this.length++;

			energy--;

			if (this.length >= this.goal) {
				this.stage = EvolutionStage.BUTTERFLY;
				return;
			}
		}

		this.turnsNeededToDigest = energy;

		// If fully digested and not butterfly, resume feeding
		if (this.turnsNeededToDigest == 0 && this.stage != EvolutionStage.BUTTERFLY) {
			this.stage = EvolutionStage.FEEDING_STAGE;
		}
	}

	// This nested class was declared public for testing purposes
	public class Segment {
		private Position position;
		private Color color;
		private Segment next;

		public Segment(Position p, Color c) {
			this.position = p;
			this.color = c;
		}

	}

	public String toString() {
		Segment s = this.head;
		String snake = "";
		while (s != null) {
			String coloredPosition = GameColors.colorToANSIColor(s.color) +
					s.position.toString() + GameColors.colorToANSIColor(Color.WHITE);
			snake = coloredPosition + " " + snake;
			s = s.next;
		}
		return snake;
	}

	public static void main(String[] args) {
 Caterpillar gus = new Caterpillar(new Position(0,1), GameColors.GREEN, 10);

        // Manually build the second and third segments
        Caterpillar.Segment second = gus.new Segment(new Position(0,0), GameColors.GREEN);
        Caterpillar.Segment third = gus.new Segment(new Position(1,0), GameColors.GREEN);
        gus.head.next = second;
        second.next = third;
        gus.tail = third;
        gus.length = 3;

        // Stack of previously occupied positions: [(2,0), (1,0), (1,1)] (top = 1,1)
        gus.positionsPreviouslyOccupied.push(new Position(2,0));
        gus.positionsPreviouslyOccupied.push(new Position(1,0));
        gus.positionsPreviouslyOccupied.push(new Position(1,1));

        System.out.println("Before eating cake:");
        System.out.println("Gus: " + gus);
        System.out.println("Stack: " + gus.positionsPreviouslyOccupied);
        System.out.println("Length: " + gus.length + ", Stage: " + gus.stage);

        // Cake with energy = 3
        Cake cake = new Cake(3);
        gus.eat(cake); // Caterpillar eats the cake

        System.out.println("\nAfter eating cake:");
        System.out.println("Gus: " + gus);
        System.out.println("Stack: " + gus.positionsPreviouslyOccupied);
        System.out.println("Length: " + gus.length + ", Stage: " + gus.stage);
        System.out.println("Turns needed to digest: " + gus.turnsNeededToDigest);

		gus.move(new Position(0,2));
		System.out.println("\nAfter moving:");
		System.out.println("Gus: " + gus);
		System.out.println("Stack: " + gus.positionsPreviouslyOccupied);
		System.out.println("Length: " + gus.length + ", Stage: " + gus.stage);
		System.out.println("Turns needed to digest: " + gus.turnsNeededToDigest);

    }
}