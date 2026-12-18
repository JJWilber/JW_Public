using System;
using System.Data.SqlTypes;
using System.IO;
using System.Runtime.InteropServices;

namespace LinRegClr
{
    // Common code for computing linear regression values, such as slope, intercept, and R-squared.
    [Serializable]
    [StructLayout(LayoutKind.Sequential)]
    public struct DataDescription
    {
        public int Count;   // Number of data elements
        public double X;    // Total of X values
        public double Y;    // Total of Y values
        public double X2;   // Total of X-squared values
        public double Y2;   // Total of Y-squared values
        public double XY;   // Total of X * Y for all data points

        /// <summary>
        /// Computes population standard deviation
        /// </summary>
        /// <param name="val">Sum of all values for val</param>
        /// <param name="val2">Sum of all values for val-squared</param>
        /// <returns>Population standard deviation for val</returns>
        private double StdDev(double val, double val2)
        {
            double mv2 = Mean(val2);    // E(x^2)
            double mvSq = Mean(val);
            mvSq *= mvSq;               // E(x)^2

            return Math.Sqrt(mv2 - mvSq);   // Sqrt(E(x^2) - E(x)^2)
        }

        /// <summary>
        /// Computes population standard deviation for X
        /// </summary>
        private double StdDevX
        {
            get
            {
                return StdDev(X, X2);
            }
        }

        /// <summary>
        /// Computes population standard deviation for Y
        /// </summary>
        private double StdDevY
        {
            get
            {
                return StdDev(Y, Y2);
            }
        }

        // Computes covariance between X and Y
        private double Covar
        {
            get
            {
                double mxy = Mean(XY);
                double mProd = Mean(X) * Mean(Y);

                return (mxy - mProd);
            }
        }

        /// <summary>
        /// Returns covariance between X and Y, and returns NULL if no data is present
        /// </summary>
        public SqlDouble Covariance
        {
            get
            {
                if (Count == 0)
                    return SqlDouble.Null;

                return Covar;
            }
        }

        /// <summary>
        /// Computes correlation coefficient between X and Y
        /// </summary>
        public SqlDouble Correlation
        {
            get
            {
                if (Count < 2)
                    return SqlDouble.Null;

                double stDevs = StdDevX * StdDevY;

                return (stDevs != 0.0d) ? (Covar / stDevs) : double.NaN;   // Prevent divide by zero error
            }
        }

        /// <summary>
        /// Computes the slope of the linear regression line
        /// </summary>
        public SqlDouble Slope
        {
            get
            {
                if (Count <= 1)
                    return SqlDouble.Null;

                double bigXy = Count * XY;
                double xy = X * Y;

                double num = bigXy - xy;    // n * Sum(xy) - Sum(x)*Sum(y)

                double bigX2 = Count * X2;
                double sumX2 = X * X;

                double dem = bigX2 - sumX2; // n * Sum(x^2) - Sum(x)^2

                return (dem != 0.0d) ? (num / dem) : double.NaN;    // Prevent divide by zero error
            }
        }

        /// <summary>
        /// Computes the intercept of the linear regression line
        /// </summary>
        public SqlDouble Intercept
        {
            get
            {
                if (Count <= 1)
                    return SqlDouble.Null;

                double n1 = Y * X2;
                double n2 = X * XY;

                double d1 = Count * X2;
                double d2 = X * X;

                return (d1 != d2) ? ((n1 - n2) / (d1 - d2)) : double.NaN;   // Prevent divide by zero error
            }
        }

        /// <summary>
        /// Computes R-squared for the linear regression line
        /// </summary>
        public SqlDouble R2
        {
            get
            {
                SqlDouble r = Correlation;

                if (r.IsNull || (r.Value == double.NaN))
                    return r;

                return (r.Value * r.Value);
            }
        }

        /// <summary>
        /// Initializes the object before loading any points for the linear regression
        /// </summary>
        public void Init()
        {
            Count = 0;
            X = 0.0d;
            Y = 0.0d;
            X2 = 0.0d;
            Y2 = 0.0d;
            XY = 0.0d;
        }

        /// <summary>
        /// Adds a point to the linear regression computation
        /// </summary>
        /// <param name="x">Independent variable</param>
        /// <param name="y">Dependent variable</param>
        public void Add(SqlDouble x, SqlDouble y)
        {
            // If we have nulls in either argument, skip the record
            if (x.IsNull || y.IsNull)
                return;

            Count++;

            double dbx = x.Value;
            double dby = y.Value;

            X += dbx;
            Y += dby;
            X2 += (dbx * dbx);
            Y2 += (dby * dby);
            XY += (dbx * dby);
        }

        /// <summary>
        /// Merges two sets of linear regression data
        /// </summary>
        /// <param name="d">Set of linear regression data to add to the current set</param>
        public void Merge(DataDescription d)
        {
            Count += d.Count;

            X += d.X;
            Y += d.Y;
            X2 += d.X2;
            Y2 += d.Y2;
            XY += d.XY;
        }

        /// <summary>
        /// Computes the mean of the value passed
        /// </summary>
        /// <param name="x">Value used to compute mean</param>
        /// <returns>Mean value of x - This is a sum of all values.</returns>
        private double Mean(double x)
        {
            return (x / Count);
        }

        /// <summary>
        /// Reads a binary stream into this object
        /// </summary>
        /// <param name="r">Stream where contents of a DataDescription object are stored</param>
        /// <remarks>This is used to store the state of this object during long-running computations when the current thread must yield to other processes.</remarks>
        public void ReadBinary(BinaryReader r)
        {
            Count = r.ReadInt32();      // These must reference the variables in the same order as WriteBinary() below
            X = r.ReadDouble();
            Y = r.ReadDouble();
            X2 = r.ReadDouble();
            Y2 = r.ReadDouble();
            XY = r.ReadDouble();
        }

        /// <summary>
        /// Saves this object to a binary stream
        /// </summary>
        /// <param name="w">Stream from which to read the contents of a DataDescription object</param>
        /// <remarks>This is used to retrive the state of this object during long-running computations when the current thread has had to yield to other processes.
        public void WriteBinary(BinaryWriter w)
        {
            w.Write(Count);             // These must reference the variables in the same order as ReadBinary() above
            w.Write(X);
            w.Write(Y);
            w.Write(X2);
            w.Write(Y2);
            w.Write(XY);
        }
    }
}
