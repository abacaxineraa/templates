import java.util.Arrays;

public class Notes {
  public static void main(String[] args) {
    int[] array1 = {1,2};
    int[] array2 = {2,3};

    Arrays.sort(array1);
    Arrays.sort(array2);

    System.out.println(getIntersectionSize(array1, array2));
  }


  public static int getIntersectionSize(int[] arr1, int[] arr2) {
    int counter = 0;

    for (int i = 0; i < arr1.length; i++) {
      for (int j = 0; j < arr2.length; j++) {
        if (arr1[i] == arr2[j]) {
          // Found a common element
          counter++;
          break;
        }
      }
    }
    return counter;
  }

}

/* 
double[][] x = new double[x.]length][];
x[0] = new double[5];
x[i,j]

== // compares references
.equals() // compares values for strings
Arrays.equals(x, y) // compares values for arrays

//but i need to import java.util.Arrays;

the only classes that are imported by default are in java.lang package
Arrays.sort(array) // sorts the array in place
Arrays.toString(array) // returns a string representation of the array, if not it prints the reference


# Multidimensional arrays

int[][] array = {
  {1,2,3},
  {4,5,6}
};

// they all have to be the same type, but they can have different lengths

int[outer][inner]
int[][] array = new int[3][];
array[0] = new int[2];
array[1] = new int[5];
array[2] = new int[1];

this way i can reserve the memory for the outer array, but not for the inner arrays
the only dimension that has to be specified is the first one
// the rest are null by default 

// elements inside array are mutable but the lenght is not


Arrats,deepEquals() // compares all values for multidimensional arrays




Arrays.deepToString(array) // for multidimensional arrays



*/ 

