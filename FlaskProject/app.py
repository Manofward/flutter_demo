from flask import Flask
from flask_restx import Api, Resource, fields
from flask_cors import CORS

app = Flask(__name__)
CORS(app)  # Allow Flutter access

api = Api(app,
          version='1.0',
          title='Petstore API',
          description='A simple demo API for Flutter integration',
          doc='/apidocs')  # Swagger UI available here

ns = api.namespace('api', description='Pet operations')

# Data model for Swagger documentation
pet_model = api.model('Pet', {
    'id': fields.Integer(readOnly=True, description='Pet ID'),
    'name': fields.String(required=True, description='Pet name')
})

# In-memory store
pets = [
    {'id': 1, 'name': 'Dog'},
    {'id': 2, 'name': 'Cat'},
]

@ns.route('/pets')
class PetList(Resource):
    @ns.marshal_list_with(pet_model)
    def get(self):
        """List all pets"""
        return pets

    @ns.expect(pet_model)
    @ns.marshal_with(pet_model, code=201)
    def post(self):
        """Add a new pet"""
        new_pet = api.payload
        new_pet['id'] = len(pets) + 1
        pets.append(new_pet)
        return new_pet, 201

if __name__ == '__main__':
    app.run(debug=True)