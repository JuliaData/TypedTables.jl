@testset "Constructor column axes" begin
    for T in (Table, FlexTable)
        # Reject invalid columns at construction rather than when accessing a row.
        @test_throws DimensionMismatch T(a = [1, 2, 3], b = [2.0, 4.0])
        @test_throws DimensionMismatch T((a = [1, 2], b = [2.0, 4.0, 6.0]))
        @test_throws DimensionMismatch T(a = [1], b = Int[])
        @test_throws DimensionMismatch T(a = zeros(2, 3), b = zeros(3, 2))
        @test_throws DimensionMismatch T(a = [1, 2], b = [3, 4], c = [5])

        a, b = [1, 2], [2.0, 4.0]
        t = @inferred T(a = a, b = b)
        @test t[2] == (a = 2, b = 4.0)
        @test t.a === a
        @test t.b === b
        @test_throws DimensionMismatch typeof(t)((a = [1, 2, 3], b = b))
        @test_throws DimensionMismatch Tables.materializer(t)((a = a, b = [2.0]))
        @test isempty(T(a = Int[], b = Float64[]))
        @test T(a = [1, 2]; omitted = nothing)[2] == (a = 2,)
        scalar = T(a = fill(1), b = fill(2.0))
        @test axes(scalar) == ()
        @test scalar.a[] == 1
        @test scalar.b[] == 2.0

        # Views with shifted axes expose equal lengths but unequal indices.
        x = [1, 2, 3]
        va = view(x, Base.Slice(2:3))
        vb = view(x, Base.Slice(1:2))
        @test size(va) == size(vb)
        @test axes(va) != axes(vb)
        @test_throws DimensionMismatch T(a = va, b = vb)
        @test_throws DimensionMismatch T(a = va, b = [4, 5])
        shifted = T(a = va, b = view([4, 5, 6], Base.Slice(2:3)))
        @test axes(shifted) == axes(va)
        @test shifted[2] == (a = 2, b = 5)

        m = reshape(1:9, 3, 3)
        vma = view(m, Base.Slice(2:3), Base.Slice(1:2))
        vmb = view(m, Base.Slice(1:2), Base.Slice(2:3))
        @test size(vma) == size(vmb)
        @test_throws DimensionMismatch T(a = vma, b = vmb)
        mt = T(a = vma, b = vma)
        @test axes(mt) == axes(vma)
        @test mt[2, 1] == (a = 2, b = 2)
    end

    # Explicit type construction still converts columns just like the default
    # inner constructor did before adding the check.
    t = Table(a = [1, 2], b = [1.0, 2.0])
    @test typeof(t)((a = [1, 2], b = [1, 2])) == t

    # A fully specified empty-column constructor remains accepted.
    cols = NamedTuple()
    @test columns(Table{typeof(cols),1,typeof(cols)}(cols)) === cols
    @test columns(FlexTable{1}(cols)) === cols
end
