# frozen_string_literal: true

module Ruby2DieFor
  # A couple of test shapes — circles, squares, etc. — to test features quickly and easily.
  module TestShapes
    module_function

    # TODO: add random stuff — random x, y, radius, etc.
    def test_circle(x: 200, y: 200, radius: 50, color: 'random')
      Circle.new(x: x, y: y, radius: radius, color: color)
    end

    def test_square(x: 125, y: 125, size: 50, color: 'random')
      Square.new(x: x, y: y, size: size, color: color)
    end

    def test_triangle
      Triangle.new(x: 100, y: 100, size: 50, color: 'random')
    end

    RANDOM_OBJECTS = %i[test_circle test_square test_triangle].freeze
    def random_test_object
      method = RANDOM_OBJECTS.sample
      send(method)
    end

    # A little player square — comes with a player controller too!
    def player(x: 100, y: 100, size: 50, color: 'red')
      player = Square.new(x: x, y: y, size: size, color: color)
      Ruby2DieFor.implement :player_controller, for_object: player
      player
    end
  end
end
