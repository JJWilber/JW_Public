-- This is intended to be used to debug the assembly

declare @slope float;
declare @inter float;

select dbo.LinRegVer() LinRegVer
from LinRegTest1;

select @slope = dbo.LinRegSlp(X, Y)
from LinRegTest1;

select @inter = dbo.LinRegInt(X, Y)
from LinRegTest1;

select @slope Slope

select @inter Intercept

select dbo.LinRegStdErr(X, Y, @slope, @inter) StdErr
from LinRegTest1;

select dbo.LinRegR2(X, Y) R2
from LinRegTest1;

select dbo.Correl(X, Y) Correl
from LinRegTest1;

select dbo.Covar(X, Y) Covar
from LinRegTest1;
