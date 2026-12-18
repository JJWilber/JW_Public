using System;
using System.Data.SqlTypes;
using System.IO;

using Microsoft.SqlServer.Server;

namespace LinRegClr
{
    // Computes the correlation coefficient for two sets of variables
    [Serializable]
    [SqlUserDefinedAggregate(Format.UserDefined, IsInvariantToDuplicates = false, IsInvariantToNulls = false, IsInvariantToOrder = true, IsNullIfEmpty = true, MaxByteSize = 7168, Name = "Correl")]
    public struct Correl : IBinarySerialize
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

        public void Merge(Correl grp)
        {
            Data.Merge(grp.Data);
        }

        public SqlDouble Terminate()
        {
            return Data.Correlation;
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
