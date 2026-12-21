extends SceneTree

func _initialize():
    var s = JSON.parse_string(FileAccess.get_file_as_string("res://data/farm_layout.json")).salas.estufa
    var art = load("res://art/"+s.arte+".png").get_image()
    assert(art.get_size()==Vector2i(224,160))
    var grid = AStarGrid2D.new()
    grid.region = Rect2i(0,0,14,10)
    grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
    grid.update()
    for y in 10:
        for x in 14:
            grid.set_point_solid(Vector2i(x,y),s.rows[y][x]=="#")
    for obj in s.objetos:
        for c in obj.bloqueia:
            grid.set_point_solid(Vector2i(c[0],c[1]))
    var origin = Vector2i(s.spawn[0],s.spawn[1])
    for c in s.saida:
        assert(grid.get_id_path(Vector2i(c[0],c[1]), origin).size()>1)
    assert(s.vasos.size()==6)
    for c in s.vasos:
        var tile = Vector2i(c[0],c[1])
        assert(grid.is_point_solid(tile))
        # Abordagem pelo corredor inferior até a borda do canteiro.
        var edge = Vector2i(tile.x,8)
        assert(grid.get_id_path(origin,edge).size()>0)
        assert(grid.get_id_path(edge,origin).size()>0)
        assert(grid.is_point_solid(edge+Vector2i.UP))
    for pos in [Vector2i(80,70), Vector2i(111,70), Vector2i(80,95), Vector2i(111,95)]:
        assert(grid.is_point_solid(pos/16))
        assert(art.get_pixelv(pos).to_html(false)=="35202a")
    print("ESTUFA_OK 224x160, 2 saídas, 6 aproximações pela borda, 4 cantos da base")
    quit()
