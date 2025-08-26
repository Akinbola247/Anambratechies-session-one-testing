use starknet::ContractAddress;

use snforge_std::{declare, ContractClassTrait, DeclareResultTrait, start_cheat_caller_address};

use starknet::storage::StoragePointerReadAccess;

use pizza::{IPizzaFactoryDispatcher, IPizzaFactoryDispatcherTrait, PizzaFactory};


fn owner() -> ContractAddress{
    starknet::contract_address_const::<'owner'>()
}

//helper function to deploy contract
fn deploy_pizza_factory() -> (IPizzaFactoryDispatcher, ContractAddress){
    // declare the contract class
    let contract = declare("PizzaFactory").unwrap().contract_class();
    //create a mock owner address 
    let owner : ContractAddress = starknet::contract_address_const::<'owner'>();
    //compute constructor argument
    let constructor_calldata = array![owner.into()];
    //deployment logic
    let (contract_address, _) = contract.deploy(@constructor_calldata).unwrap();
    // computes dispatcher to enable us to interact with the smart contract. 
    let dispatcher = IPizzaFactoryDispatcher {contract_address};
    //returns the dispatcher and address for testing.
    (dispatcher, contract_address)
}

//Test 1 ; verify constructor
#[test]
fn test_constructor() {
    let (pizza_factory, _pizza_factory_address) = deploy_pizza_factory();
    assert_eq!(pizza_factory.get_owner(), owner());
}

//Test 2 ; check if change owner changes owner
#[test]
fn test_change_owner_should_change_owner (){
    let (pizza_factory, _pizza_factory_address) = deploy_pizza_factory();
    // create new owner
    let new_owner : ContractAddress = starknet::contract_address_const::<'new_owner'>();
   //mock owner address
    start_cheat_caller_address(_pizza_factory_address, owner());
    pizza_factory.change_owner(new_owner);
    assert_eq!(pizza_factory.get_owner(), new_owner);
}

//Test 3 - test non-owners cannot change ownership
#[test]
#[should_panic(expected : "Only the owner can set ownership")]
fn test_change_owner_should_panic_when_changed(){
  let (pizza_factory, _pizza_factory_address) = deploy_pizza_factory();
  //create a new owner address 
  let new_owner : ContractAddress = starknet::contract_address_const::<'new_owner'>();
  //create a non owner address 
  let non_owner : ContractAddress = starknet::contract_address_const::<'non_owner'>();
   start_cheat_caller_address(_pizza_factory_address, non_owner);
   pizza_factory.change_owner(new_owner);
}

//Test 4 - test if non owner cannot make pizza 
#[test]
#[should_panic(expected: "Only the owner can make pizza")]
fn test_non_owner_cannot_make_pizza(){
    let (pizza_factory, _pizza_factory_address) = deploy_pizza_factory();
    let non_owner : ContractAddress = starknet::contract_address_const::<'non_owner'>();
    start_cheat_caller_address(_pizza_factory_address, non_owner);
    pizza_factory.make_pizza();
}

//Test 4 - test if owner can make pizza 
#[test]
fn test_if_owner_can_make_pizza(){
    let (pizza_factory, _pizza_factory_address) = deploy_pizza_factory();
    start_cheat_caller_address(_pizza_factory_address, owner());
    pizza_factory.make_pizza();
    assert_eq!(pizza_factory.count_pizza(), 1);
}

//Test 5 - test if multiple pizzas can be made by owner
#[test]
fn test_if_owner_can_make_multiple_pizzas() {
    let (pizza_factory, _pizza_factory_address) = deploy_pizza_factory();
    start_cheat_caller_address(_pizza_factory_address, owner());
    pizza_factory.make_pizza();
    assert_eq!(pizza_factory.count_pizza(), 1);
    pizza_factory.make_pizza();
    assert_eq!(pizza_factory.count_pizza(), 2);
    pizza_factory.make_pizza();
    assert_eq!(pizza_factory.count_pizza(), 3);
    pizza_factory.make_pizza();
    assert_eq!(pizza_factory.count_pizza(), 4);
}

//Test 6 - test if pizza count is the same after ownership change 
#[test]
fn test_if_counter_not_affected_after_ownership_change(){
    let (pizza_factory, _pizza_factory_address) = deploy_pizza_factory();
    let new_owner : ContractAddress = starknet::contract_address_const::<'new_owner'>();

    start_cheat_caller_address(_pizza_factory_address, owner());
    pizza_factory.make_pizza();
    assert_eq!(pizza_factory.count_pizza(), 1);
    pizza_factory.make_pizza();
    assert_eq!(pizza_factory.count_pizza(), 2);
    pizza_factory.make_pizza();
    assert_eq!(pizza_factory.count_pizza(), 3);
    pizza_factory.make_pizza();
    assert_eq!(pizza_factory.count_pizza(), 4);
    pizza_factory.change_owner(new_owner);
     assert_eq!(pizza_factory.count_pizza(), 4);
}

//Test 7 - test only owner can increase peperoni and pineaple in inventory 
#[test]
fn test_pepperoni_pineapple_increment_by_owner(){
    let (pizza_factory, _pizza_factory_address) = deploy_pizza_factory();
    start_cheat_caller_address(_pizza_factory_address, owner());
    pizza_factory.increase_pepperoni(10);
    pizza_factory.increase_pineapple(10);
}