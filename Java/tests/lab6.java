import java.util.Iterator;


public interface Destroyable {
    String getInside(); // gets name for Fish, color for Wagon
}



public class lab6 {
    public static void main(String[] args) {
    
        Fish[][] aquariums = {
            {new Fish("Goldfish"), new Fish("Guppy"), new Fish("Betta")},
            {new Fish("Angelfish"), new Fish("Molly"), new Fish("Platy")},
            {new Fish("Tetra"), new Fish("Cichlid"), new Fish("Catfish")}
        };

        FishStore store = new FishStore(aquariums);

        for (Fish fish : store) {
            System.out.println(fish);
        }
    }

    public static class Fish implements Destroyable {
        private String name;

        public Fish(String name) {
            this.name = name;
        }

        @Override
        public String toString() {
            return "Fish: " + name;
        }

        public String getInside() {
            return name;
        }
    }

    public static class FishStore implements Iterable<Fish>, Comparable<FishStore> {
        private Fish[][] aquariums;

        // constructor
        public FishStore(Fish[][] aquariums) {
            this.aquariums = aquariums;
        }

        // iterator is inside fishstore
        @Override
        public Iterator<Fish> iterator() {
            return new Fisherator();
        }

        private class Fisherator implements Iterator<Fish> {
            // iterator fields
            // these keep track of current, and get ++ at the end
            private int row;
            private int col;

            // constructor
            public Fisherator() {
                this.row = 0;
                this.col = 0;
            }

            // methods
            @Override
            public boolean hasNext() {
                return row < aquariums.length && col < aquariums[0].length;
            }

            @Override
            public Fish next() {
                Fish currentFish = aquariums[row][col]; //[#of[]],[#e]
                col++;
                if (col >= aquariums[0].length) {
                    col = 0;
                    row++;
                }
                return currentFish;
            }
        }

        // comparable implementation
        @Override
        public int compareTo(FishStore other) {
            int thisCount = countFishes();
            int otherCount = other.countFishes();
            return Integer.compare(thisCount, otherCount); // -1, 0, 1
        }

        private int countFishes() {
            int count = 0;
            for (Fish fish : this) {
                count++;
            }
            return count;
        }



    }



public static class Wagon implements Destroyable {
    private String color;
    private Wagon next;

    public Wagon(String color) {
        this.name = color;
        this.next = null;
    }

    public void setNext(Wagon next) {
        this.next = next;
    }

    public Wagon getNext() {
        return next;
    }

    public String getColor() {
        return color;
    }

    public String getInside() {
        return color;
    }

    @Override
    public String toString() {
        return "Wagon: " + color;
    }
}

public static class Train implements Iterable<Wagon>, Comparable<Train> {
    private Wagon head;

    // constructor
    public Train(Wagon head) {
        this.head = head;
    }

    // iterator is inside Train
    @Override
    public Iterator<Wagon> iterator() {
        return new TrainIterator();
    }

    private class TrainIterator implements Iterator<Wagon> {
        private Wagon current;

        // constructor
        public TrainIterator() {
            this.current = head;
        }

        // methods
        @Override
        public boolean hasNext() {
            return current != null;
        }

        @Override
        public Wagon next() {
            Wagon temp = current;
            current = current.getNext();
            return temp;
        }
    }

    public int countWagons() {
        int count = 0;
        for (Wagon wagon : this) {
            count++;
        }
        return count;
    }

    // comparable implementation compare by color of wagons
    @Override
    public int compareTo(Train other) {
        Iterator<Wagon> thisIter = this.iterator();
        Iterator<Wagon> otherIter = other.iterator();
        while (thisIter.hasNext() && otherIter.hasNext()) {
            String thisColor = thisIter.next().getColor();
            String otherColor = otherIter.next().getColor();
            int cmp = thisColor.compareTo(otherColor); // lexicographical comparison
            if (cmp != 0) {
                return cmp;
            }
        }
        return Integer.compare(this.countWagons(), other.countWagons());
    }
}


/* 
feel free to create your own interface and implement it! The sky is the limit!
ideas: create an interface "Storeable" with methods like getInventory() and implement it in Fish class (flesh), and in Wagon class (cargo).
  */


}
