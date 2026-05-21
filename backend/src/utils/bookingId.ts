export function generateBookingId(): string {
  const year = new Date().getFullYear();
  const random5Digit = Math.floor(10000 + Math.random() * 90000);
  return `BK-${year}-${random5Digit}`;
}
