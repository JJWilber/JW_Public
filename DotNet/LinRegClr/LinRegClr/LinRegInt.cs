using System;
using System.Data.SqlTypes;
using System.IO;

using Microsoft.SqlServer.Server;

namespace LinRegClr
{
    // Computes the intercept of a linear regression line
    [Serializable]
    [SqlUserDefinedAggregate(Format.UserDefined, IsInvariantToDuplicates = false, IsInvariantToNulls = false, IsInvariantToOrder = true, IsNullIfEmpty = true, MaxByteSize = 7168, Name = "LinRegInt")]
    public struct LinRegInt : IBinarySerialize
    {
        public DataDescription Data;

        public void Init()
        {
            Data.Init();
        }

        public void Accumulate(SqlDouble x, SqlDouble y)
        {
            Data.Add(x, y);
        }

        public void Merge(LinRegInt grp)
        {
            Data.Merge(grp.Data);
        }

        public SqlDouble Terminate()
        {
            return Data.Intercept;
        }

        public void Read(BinaryReader r)
        {
            Data.ReadBinary(r);
        }

        public void Write(BinaryWriter w)
        {
            Data.WriteBinary(w);
        }
    }
}
