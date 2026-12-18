using System;
using System.Data.SqlTypes;
using System.IO;

using Microsoft.SqlServer.Server;

namespace LinRegClr
{
    // Computes the standard error for a linear regression line
    [Serializable]
    [SqlUserDefinedAggregate(Format.UserDefined, IsInvariantToDuplicates = false, IsInvariantToNulls = false, IsInvariantToOrder = true, IsNullIfEmpty = true, MaxByteSize = 7168, Name = "LinRegStdErr")]
    public struct LinRegStdErr : IBinarySerialize
    {
        public int n;
        public double y_err_sum;

        public void Init()
        {
            n = 0;
            y_err_sum = 0.0d;
        }

        // We can't compute StdErr for y = mx + b until we know m and b
        // y' = mx + b   n is number of data points
        // s = SQRT(SUM((y - y')^2) / (n - 2))
        // To find the standard error for column Y, first find the slope
        // and the intercept:
        // set @m = (select LinRegSlp(X, Y) from DataTbl);
        // set @b = (select LinRegInt(X, Y) from DataTbl);
        // Use those values to find the standard error:
        // set @stderr = (select LinRegStdErr(X, Y, @m, @b) from DataTbl);
        // Alternatively, you could put @m and @b into columns and do this:
        // set @stderr = (select LinRegStdErr(X, Y, M, B) from DataTbl);
        // Keep in mind that this makes it possible that there could be
        // different values of M and B for some XY pairs, which can cause
        // erroneous results.
        public void Accumulate(SqlDouble x, SqlDouble y, SqlDouble m, SqlDouble b)
        {
            // If any of the parameters is NULL, skip this record
            if (x.IsNull || y.IsNull || m.IsNull || b.IsNull)
                return;

            n++;

            double yp = (m.Value * x.Value) + b.Value;
            double errDiff = y.Value - yp;
            y_err_sum += (errDiff * errDiff);
        }

        public void Merge(LinRegStdErr grp)
        {
            n += grp.n;
            y_err_sum += grp.y_err_sum;
        }

        public SqlDouble Terminate()
        {
            if (n <= 2)     // If there are two or fewer data points
                return SqlDouble.Null;

            double errSq = y_err_sum / (n - 2);

            return Math.Sqrt(errSq);
        }

        public void Read(BinaryReader r)
        {

            n = r.ReadInt32();          // These must reference the variables in the same order as Write() below
            y_err_sum = r.ReadDouble();
        }

        public void Write(BinaryWriter w)
        {
            w.Write(n);                 // These must reference the variables in the same order as Read() above
            w.Write(y_err_sum);
        }
    }
}
