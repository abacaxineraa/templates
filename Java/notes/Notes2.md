# Notes: COMP250 - Assignment 2 (Fall 2025)

### Segment (Nested Class)

*   `Position`: (x, y) coordinates.
*   `Color`: 
*   `Segment`: A reference to the **next segment** in the body. It is `null` if it is the last segment.

### `Caterpillar` Class

*   `Segment head`
*   `Segment tail`
*   `int length` 
*   `EvolutionStage stage`: The current stage (an enumeration, comparable using `==` and `!=`).
*   `MyStack<Position> positionsPreviouslyOccupied`: All previously occupied positions, with the **most recent one on the top of the stack** 
*   `int goal`: num of segments to be a butterfly 
*   `int turnsNeededToDigest`: num of turns remaining before the caterpillar is ready for its next bite.
*   `randNumGenerator`: A static field of type `Random`.

## 5. Safe Assumptions and Premises

You can always assume the following throughout the assignment]:
*   The caterpillar will **always move before attempting to eat**.
*   The caterpillar will eat only when it is in a **feeding stage**.
*   Methods will be tested only with **valid inputs**; `null` is **not** a valid input.
*   The `goal` will always be initialized with a value **greater than 1**.
*   None of the methods will be called if the caterpillar is in a **`butterfly`** or **`entangled`** stage.

***

## 6. Method Implementation Details

### Step 1: Growing the Basics

#### `Caterpillar(Position p, Color c, int goal)`
*   Creates a caterpillar with a single segment at the given position and color.
*   The initial stage is `feeding stage`.
*   **Complexity:** O(1).

#### `getSegmentColor(Position p)`
*   Returns the color of the segment at the given position.
*   Returns `null` if no segment is found at that position.
*   **Complexity:** O(n), where $n$ is the number of segments.

#### `eat(Fruit f)`
*   The caterpillar grows by adding a new segment at the **tail**.
*   The new segment's color matches the fruit ingested.
*   The new segment's position must be the **most recent position previously occupied** (retrieved from the top of the stack).
*   Update all relevant fields (e.g., `length`, `tail`).
*   **Complexity:** O(1).

#### `move(Position p)` (Base Functionality)
*   Attempts to move the head (and the entire body) to the input position `p`.
*   **Reachability Rule:** `p` must be **orthogonally connected** to the head’s current position. If not, raise an `IllegalArgumentException`.
*   **Collision Rule:** If `p` is already occupied by any segment, a collision occurs, and the caterpillar enters the **`ENTANGLED`** stage.
*   **Valid Movement:** Positions of all segments are updated forward (e.g., the head takes `p`, the old head position moves to the next segment, etc.), while colors remain the same [19, 20].
*   The position left by the tail must be added to the stack of previously occupied positions (it becomes the new top element).
*   **Complexity:** O(n), where $n$ is the number of segments.

### Step 2: Tricky Treats

#### `eat(Pickle p)`
*   Causes the caterpillar to **retrace its steps**, updating segments accordingly.
*   The position where the pickle was found **should not be added** to the stack of previously occupied positions.
*   (Example: If segments were `(2,2) (2,1) (3,1)` and top of stack was `(2,3)`, the new segments are `(2,3) (2,2) (2,1)`).
*   **Complexity:** O(n).

#### `eat(Lollipop lolly)`
*   **Shuffles all the colors** of the caterpillar's segments.
*   Must be implemented using the **Fisher–Yates shuffle algorithm**.
*   **Shuffle Steps** (O(n) time, O(n) space):
    1.  Copy all colors into an array.
    2.  Shuffle the array using the `randNumGenerator`: Iterate $i$ from $n-1$ down to 1, select a random integer $j$ such that $0 \le j \le i$, and swap $a[j]$ and $a[i]$.
    3.  Use the shuffled array to update the colors in all segments.
*   **Complexity:** O(n).

#### `eat(IceCream gelato)`
*   The body performs a **full reversal** (the tail becomes the new head).
*   The **new head** acquires the color `GameColors.BLUE`.
*   All other segments retain their original colors.
*   The stack of previously occupied positions must be **emptied**.
*   **Complexity:** O(n).

### Step 3: Gus’s Greatest Challenges

#### `eat(SwissCheese cheese)`
*   The caterpillar **shrinks**, losing **every other segment** of its body.
*   The remaining segments must still appear **adjacent**.
*   The original head maintains its position, and only the **first half (rounding up)** of the segments' positions will be maintained.
*   The stack of previously occupied positions must be updated accordingly (old, lost segment positions are added to the stack).
*   **Complexity:** O(n).

#### `eat(Cake cake)`
*   The caterpillar enters the **`GROWING STAGE`**.
*   The body grows by the **minimum** between: the cake's energy and the number of previously occupied positions that are currently **available** (not occupied by an existing segment) [27, 28].
*   New segments are added at the tail and have a **random color**.
    *   Random color generation: Generate a random index to select a color from the array `GameColors.SEGMENT COLORS`.
*   **Undigested Energy:** If the cake's energy is not fully consumed in this method, the remainder is stored in `turnsNeededToDigest`.
*   **Stage Updates:**
    *   If the `BUTTERFLY` stage is reached during growth, the stage must be updated, and the method must **terminate immediately**.
    *   If all energy is consumed (and `BUTTERFLY` stage is not reached), the **`FEEDING STAGE` should be resumed**.
*   **Complexity:** O(n*m), where $n$ is the number of segments and $m$ is the energy provided by the cake.

#### `move(Position p)` (Digestive Functionality Addition)
*   This functionality is added to the existing `move(Position p)` method.
*   If the caterpillar is in the **`GROWING STAGE`** (digesting a cake):
    *   A segment with a **random color** should be added at the tail.
    *   `turnsNeededToDigest` must be decreased.
    *   The stage might update to `BUTTERFLY` if the `goal` is reached.
    *   If digestion is fully completed (but `BUTTERFLY` stage was not reached), the **`FEEDING STAGE` should be resumed**.
*   **Complexity:** O(n), where $n$ is the number of segments.