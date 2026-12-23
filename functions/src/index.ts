/**
 * AMBULINK Cloud Functions entry point.
 * All booking state changes run here, server-side, inside Firestore transactions.
 */
export {
  getNearbyAmbulances,
  getFareEstimate,
  getRoute,
  createBooking,
  cancelBooking,
  rateTrip,
  getNearbyRides,
  getRideEstimate,
  createRide,
  getDeliveryEstimate,
  createDelivery,
} from './callable/patient';
export {
  setDriverAvailability,
  submitDriverVerification,
  acceptBooking,
  rejectBooking,
  updateTripStatus,
  withdrawFromBooking,
  confirmCashPayment,
} from './callable/driver';
export {
  adminReviewDriver,
  adminSetUserSuspended,
  adminAssignDriver,
  adminCancelBooking,
  adminGetStats,
} from './callable/admin';
export { deleteAccount, requestAccountRecovery, switchMode } from './callable/account';
export { dispatchTimeout, dispatchSweeper, staleDriverSweeper } from './triggers';
