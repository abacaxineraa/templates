package assignment3;

import java.lang.reflect.Array;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.NoSuchElementException;

public class Catfeinated implements Iterable<Cat> {
	public CatNode root;

	public Catfeinated() {
	}


	public Catfeinated(CatNode dNode) {
		this.root = dNode;
	}

	// Constructor that makes a shallow copy of a Catfeinated cafe
	// New CatNode objects, but same Cat objects
	public Catfeinated(Catfeinated cafe) {
		this.root = copyHelper(cafe.root);
	}

	private CatNode copyHelper(CatNode node) {
		if (node == null) {
			return null;
		}
		CatNode newNode = new CatNode(node.catEmployee);
		newNode.senior = copyHelper(node.senior);
		newNode.junior = copyHelper(node.junior);
		if (newNode.senior != null) {
			newNode.senior.parent = newNode;
		}
		if (newNode.junior != null) {
			newNode.junior.parent = newNode;
		}
		return newNode;
	}
	


	//  same methods in Cat object, but called from root
	public void hire(Cat c) {
		if (root == null) 
			root = new CatNode(c);
		else
			root = root.hire(c);
	}
	public void retire(Cat c) {
		if (root != null)
			root = root.retire(c);
	}
	public Cat findMostSenior() {
		if (root == null)
			return null;
		return root.findMostSenior();
	}
	public Cat findMostJunior() {
		if (root == null)
			return null;
		return root.findMostJunior();
	}

	// manual implementation of priority queue
	public ArrayList<Cat> buildHallOfFame(int numOfCatsToHonor) {
    ArrayList<Cat> hallOfFame = new ArrayList<>();
    if (root == null || numOfCatsToHonor == 0) return hallOfFame;

    ArrayList<CatNode> frontier = new ArrayList<>();
    frontier.add(root);

    while (!frontier.isEmpty() && hallOfFame.size() < numOfCatsToHonor) {
        int maxIndex = 0;

		// find index of max fur thickness in frontier
        for (int i = 1; i < frontier.size(); i++) {
            if (frontier.get(i).catEmployee.getFurThickness() >
                frontier.get(maxIndex).catEmployee.getFurThickness()) {
                maxIndex = i;
            }
        }

		// found, now move it to hall of fame
        CatNode best = frontier.remove(maxIndex);
        hallOfFame.add(best.catEmployee);

        // whichever order 
        if (best.junior != null) frontier.add(best.junior);
        if (best.senior != null) frontier.add(best.senior);
    }

    return hallOfFame;
}

	// Returns the expected grooming cost the cafe has to incur in the next numDays days
	public double budgetGroomingExpenses(int numDays) {
		double totalCost = 0.0;

		Iterator<Cat> it = iterator();
		while (it.hasNext()) {
			Cat currentCat = it.next();
			if (currentCat.getDaysToNextGrooming() <= numDays) {
				totalCost += currentCat.getExpectedGroomingCost();
			}
		}
		return totalCost;
	}

	// returns a list of list of Cats. 
	// The cats in the list at index 0 need be groomed in the next week. 
	// The cats in the list at index i need to be groomed in i weeks. 
	// Cats in each sublist are listed in from most senior to most junior.
	/*
	public ArrayList<ArrayList<Cat>> getGroomingSchedule() {
		ArrayList<ArrayList<Cat>> schedule = new ArrayList<>();

		Iterator<Cat> it = iterator();
		while (it.hasNext()) {
			Cat currentCat = it.next();
			int daysUntilGrooming = currentCat.getDaysToNextGrooming();
			int weekIndex = daysUntilGrooming / 7;

			// add weeks if needed
			while (schedule.size() <= weekIndex) {
				schedule.add(new ArrayList<Cat>());
			}

			// add the cat
			schedule.get(weekIndex).add(currentCat);
		}

		// sort each sublist by seniority -> already in order because BST in-order traversal
		return schedule;
	}
*/
public ArrayList<ArrayList<Cat>> getGroomingSchedule() {

    ArrayList<ArrayList<Cat>> schedule = new ArrayList<>();
    if (root == null) return schedule;

    // BFS queue
    ArrayList<CatNode> queue = new ArrayList<>();
    queue.add(root);

    int index = 0;

    while (index < queue.size()) {
        CatNode node = queue.get(index++);
        Cat c = node.catEmployee;

        int days = c.getDaysToNextGrooming();
        int bucket = days / 7;

        // grow schedule list if needed
        while (schedule.size() <= bucket)
            schedule.add(new ArrayList<>());

        // add the cat to the correct week
        schedule.get(bucket).add(c);

        // IMPORTANT: add children RIGHT FIRST, then LEFT
        if (node.senior != null) queue.add(node.senior);
        if (node.junior != null) queue.add(node.junior);
    }

// sort inner lists by seniority
for (ArrayList<Cat> week : schedule) {
	week.sort((a, b) -> b.getMonthHired() - a.getMonthHired());
}
    return schedule;
}

	public Iterator<Cat> iterator() {
		return new CatfeinatedIterator();
	}


	public static class CatNode {
		public Cat catEmployee;
		public CatNode junior;
		public CatNode senior;
		public CatNode parent;

		public CatNode(Cat c) {
			this.catEmployee = c;
			this.junior = null;
			this.senior = null;
			this.parent = null;
		}

	
		
    public CatNode hire(Cat c) {
        if (c.compareTo(this.catEmployee) > 0) { // more senior
            if (this.senior == null) {
                CatNode newNode = new CatNode(c);
                this.senior = newNode;
                newNode.parent = this;
                newNode.upheap();
                return newNode.getRoot();
            }
            return this.senior.hire(c);
        } else { // more junior
            if (this.junior == null) {
                CatNode newNode = new CatNode(c);
                this.junior = newNode;
                newNode.parent = this;
                newNode.upheap();
                return newNode.getRoot();
            }
            return this.junior.hire(c);
        }
    }

    public void rotateRight() { // lift senior child
        CatNode L = this.senior;
        if (L == null) return;

        this.senior = L.junior;
        if (L.junior != null) L.junior.parent = this;

        L.junior = this;

        L.parent = this.parent;
        if (this.parent != null) {
            if (this.parent.senior == this) this.parent.senior = L;
            else this.parent.junior = L;
        }
        this.parent = L;
    }

    public void rotateLeft() { // lift junior child
        CatNode R = this.junior;
        if (R == null) return;

        this.junior = R.senior;
        if (R.senior != null) R.senior.parent = this;

        R.senior = this;

        R.parent = this.parent;
        if (this.parent != null) {
            if (this.parent.senior == this) this.parent.senior = R;
            else this.parent.junior = R;
        }
        this.parent = R;
    }

    public void upheap() {
        while (this.parent != null &&
               this.catEmployee.getFurThickness() > this.parent.catEmployee.getFurThickness()) {

            if (this.parent.senior == this) this.parent.rotateRight();
            else this.parent.rotateLeft();
        }
    }

    public void downheap() {
        CatNode curr = this;
        while (true) {
            CatNode swapChild = null;

            if (curr.senior != null && curr.junior != null) {
                swapChild = (curr.senior.catEmployee.getFurThickness() >
                             curr.junior.catEmployee.getFurThickness()) ? curr.senior : curr.junior;
            } else if (curr.senior != null) {
                swapChild = curr.senior;
            } else if (curr.junior != null) {
                swapChild = curr.junior;
            }

            if (swapChild != null && swapChild.catEmployee.getFurThickness() > curr.catEmployee.getFurThickness()) {
                if (swapChild == curr.senior) curr.rotateRight();
                else curr.rotateLeft();
            } else {
                break;
            }
        }
    }

    public CatNode retire(Cat c) {
        if (c.equals(this.catEmployee)) {
            // Case 1: No children
            if (this.senior == null && this.junior == null) {
                if (this.parent != null) {
                    if (this.parent.senior == this) this.parent.senior = null;
                    else this.parent.junior = null;
                }
                return this.getRoot();
            }

            // Case 2: One child
            if (this.senior == null || this.junior == null) {
                CatNode child = (this.senior != null) ? this.senior : this.junior;
                child.parent = this.parent;
                if (this.parent != null) {
                    if (this.parent.senior == this) this.parent.senior = child;
                    else this.parent.junior = child;
                }
                child.downheap();
                return child.getRoot();
            }

			// Case 3: Two children
			// find the most junior node in the senior (left) subtree
			CatNode replacement = this.senior;
			while (replacement.junior != null) {
				replacement = replacement.junior;
			}
			this.catEmployee = replacement.catEmployee;             // copy data
			replacement.retire(replacement.catEmployee);           // remove replacement node
            this.downheap();
            return this.getRoot();
        } else if (c.compareTo(this.catEmployee) > 0) {
            if (this.senior != null) return this.senior.retire(c);
        } else {
            if (this.junior != null) return this.junior.retire(c);
        }
        return this.getRoot();
    }

    public CatNode getRoot() {
        CatNode node = this;
        while (node.parent != null) node = node.parent;
        return node;
    }

		// find the cat with highest seniority in the tree rooted at this
		public Cat findMostSenior() {
			if (this.senior == null) {
				return this.catEmployee;
			} else {
				return this.senior.findMostSenior();
			}
		}

		// find the cat with lowest seniority in the tree rooted at this
		public Cat findMostJunior() {
			if (this.junior == null) {
				return this.catEmployee;
			} else {
				return this.junior.findMostJunior();
			}
		}


		public String toString(String prefix) {
			StringBuilder result = new StringBuilder(prefix + this.catEmployee.toString() + "\n");
			if (this.junior != null) {
				result.append(this.junior.toString(prefix + "  Junior -> "));
			}
			if (this.senior != null) {
				result.append(this.senior.toString(prefix + "  Senior -> "));
			}
			if (this.parent != null) {
				result.append(prefix + "  Parent -> " + this.parent.catEmployee.toString() + "\n");
			}
			return result.toString();
		}

		// Overloaded method to start without a prefix
		public String toString() {
			StringBuilder sb = new StringBuilder();
			buildTreeString(this, sb, "", "");
			return sb.toString();
		}

		private void buildTreeString(CatNode node, StringBuilder sb, String prefix, String childPrefix) {
			if (node != null) {
				sb.append(prefix);
				sb.append(node.catEmployee.toString());
				sb.append('\n');
				buildTreeString(node.senior, sb, childPrefix + "├── ", childPrefix + "│   ");
				buildTreeString(node.junior, sb, childPrefix + "└── ", childPrefix + "    ");
			}
		}
	}


	public class CatfeinatedIterator implements Iterator<Cat> {

		private ArrayList<Cat> catsList;
		private int index = 0;

		public CatfeinatedIterator() {
			this.catsList = new ArrayList<Cat>();
			inOrderTraversal(root);
		}

		private void inOrderTraversal(CatNode node) {
			if (node == null) {
				return;
			}

			// from right to left for ascending seniority
			inOrderTraversal(node.senior);
			catsList.add(node.catEmployee);
			inOrderTraversal(node.junior);
		}

		public Cat next(){
			if (!hasNext()) {
				throw new NoSuchElementException("No more cats to iterate.");
			}
			Cat nextCat = catsList.get(index);
			index++;
			return nextCat;
		}

		public boolean hasNext() {
			return index < catsList.size();
		}

	}

	public static void main(String[] args) {
Cat B = new Cat("Buttercup", 45, 53, 5, 85.0);
Cat C = new Cat("Chessur", 8, 23, 2, 250.0);
Cat J = new Cat("Jonesy", 0, 21, 12, 30.0);
Cat JJ = new Cat("JIJI", 156, 17, 1, 30.0);
Cat JTO = new Cat("J. Thomas O’Malley", 21, 10, 9, 20.0);
Cat MrB = new Cat("Mr. Bigglesworth", 71, 0, 31, 55.0);
Cat MrsN = new Cat("Mrs. Norris", 100, 68, 15, 115.0);
Cat T = new Cat("Toulouse", 180, 37, 14, 25.0);

		Catfeinated cafe = new Catfeinated();

cafe.hire(B);
cafe.hire(T);
cafe.hire(MrB);
cafe.hire(MrsN);
cafe.hire(J);
cafe.hire(C);
cafe.hire(JJ);
cafe.hire(JTO);
cafe.hire(new Cat("Blofeld’s cat", 6, 72, 18, 120.0));
cafe.hire(new Cat("Lucifer", 10, 44, 20, 50.0));


System.out.println(cafe.findMostSenior()); // displays Jonesy(0 , 21)
System.out.println(cafe.findMostJunior()); // displays Toulouse(180 , 37)
System.out.println(cafe.buildHallOfFame(3)); // displays [Blofeld’s cat(6 , 72), Mrs. Norris(100 , 68), Buttercup(45 , 53)]
System.out.println(cafe.budgetGroomingExpenses(13)); // displays 415.0
System.out.println(cafe.getGroomingSchedule());

		// edge cases 
		
	}


}


