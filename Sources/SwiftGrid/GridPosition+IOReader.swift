import AcFoundation

extension GridPosition: IOConversion, IOReader.Component, IOReader.Numeric
where Scalar: IOReader.Component {}
